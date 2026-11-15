import { randomUUID } from 'node:crypto';
import { Prisma } from '@prisma/client';
import { prisma, withTx, type Conn, type Tx } from '../../db/client.js';
import type { OrderSheetStatus } from '../../db/types.js';
import { conflict, notFound, unprocessable } from '../../lib/errors.js';
import { isPrivileged, type Actor } from '../../lib/http.js';
import { decodeCursor, keysetBeforeWhere, paginate, toPaginatedResponse } from '../../lib/pagination.js';
import { createPurchaseRequest } from '../purchase-requests/purchase-requests.service.js';
import type {
  CreateOrderSheetBatchInput,
  CreateOrderSheetInput,
  ListOrderSheetsQuery,
  MoveToShortageInput,
  UpdateOrderSheetInput,
} from './order-sheets.schemas.js';

const orderSheetSelect = {
  id: true,
  productId: true,
  quantity: true,
  unitPrice: true,
  stockSnapshot: true,
  lineTotal: true,
  poNumber: true,
  status: true,
  notes: true,
  invoiceId: true,
  version: true,
  createdAt: true,
  updatedAt: true,
  product: {
    select: {
      barcode: true,
      itemName: true,
      tradeName: true,
      hasIssue: true,
    },
  },
  creator: {
    select: {
      id: true,
      email: true,
      role: true,
    },
  },
} satisfies Prisma.OrderSheetSelect;

type RawOrderSheetRow = Prisma.OrderSheetGetPayload<{ select: typeof orderSheetSelect }>;

const serializeOrderSheet = (row: RawOrderSheetRow) => ({
  id: row.id,
  productId: row.productId,
  productSku: row.product.barcode ?? '',
  productBarcode: row.product.barcode,
  productItemName: row.product.itemName,
  productTradeName: row.product.tradeName,
  productHasIssue: row.product.hasIssue,
  quantity: row.quantity.toFixed(2),
  unitPrice: row.unitPrice.toFixed(2),
  stockSnapshot: row.stockSnapshot.toFixed(2),
  lineTotal: row.lineTotal.toFixed(2),
  poNumber: row.poNumber,
  status: row.status,
  notes: row.notes,
  invoiceId: row.invoiceId,
  createdBy: row.creator,
  version: row.version,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
});

const visibleTo = (actor: Actor): Prisma.OrderSheetWhereInput =>
  isPrivileged(actor) ? {} : { createdBy: actor.id };

interface LockedOrderSheetRow {
  status: OrderSheetStatus;
  version: number;
  createdBy: string;
  productId: string;
  quantity: Prisma.Decimal;
}

/** NOWAIT: if an invoice transaction holds the row, fail fast with 409 instead of queueing. */
async function lockMutableOrderSheet(tx: Tx, actor: Actor, id: string, expectedVersion: number): Promise<LockedOrderSheetRow> {
  const [row] = await tx.$queryRaw<LockedOrderSheetRow[]>`
    SELECT status, version, created_by AS "createdBy", product_id AS "productId", quantity
    FROM order_sheets
    WHERE id = ${id}::uuid AND deleted_at IS NULL
    FOR UPDATE NOWAIT
  `;

  if (!row || (!isPrivileged(actor) && row.createdBy !== actor.id)) throw notFound('Order sheet');
  if (row.status !== 'pending') {
    throw conflict('ORDER_SHEET_NOT_PENDING', `Order sheet is already ${row.status} and can no longer change`, {
      status: row.status,
    });
  }
  if (row.version !== expectedVersion) {
    throw conflict('VERSION_CONFLICT', 'Order sheet was modified by another request', { currentVersion: row.version });
  }

  return row;
}

export async function getOrderSheet(conn: Conn, actor: Actor, id: string) {
  const row = await conn.orderSheet.findFirst({
    where: { AND: [{ id, deletedAt: null }, visibleTo(actor)] },
    select: orderSheetSelect,
  });
  if (!row) throw notFound('Order sheet');
  return serializeOrderSheet(row);
}

export async function listOrderSheets(actor: Actor, query: ListOrderSheetsQuery) {
  const page = Math.max(1, query.page ?? 1);
  const limit = Math.max(1, Math.min(100, query.limit ?? 10));
  const skip = (page - 1) * limit;

  const andFilters: Prisma.OrderSheetWhereInput[] = [{ deletedAt: null }, visibleTo(actor)];
  if (query.status) andFilters.push({ status: query.status });
  if (query.createdBy) andFilters.push({ createdBy: query.createdBy });

  const where: Prisma.OrderSheetWhereInput = { AND: andFilters };

  const [total, rows] = await Promise.all([
    prisma.orderSheet.count({ where }),
    prisma.orderSheet.findMany({
      where,
      select: orderSheetSelect,
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      skip,
      take: limit,
    }),
  ]);

  return toPaginatedResponse(rows.map(serializeOrderSheet), total, page, limit);
}

/** FOR UPDATE serializes concurrent orders on this product and enables atomic stock deduction. */
export async function createOrderSheet(tx: Tx, actor: Actor, input: CreateOrderSheetInput) {
  const [product] = await tx.$queryRaw<{ id: string; itemName: string; stock: Prisma.Decimal }[]>`
    SELECT id, item_name AS "itemName", stock
    FROM products
    WHERE id = ${input.productId}::uuid AND deleted_at IS NULL
    FOR UPDATE
  `;
  if (!product) throw unprocessable('PRODUCT_UNAVAILABLE', 'Product does not exist or was deleted');

  // Atomically decrement stock at database level under transaction lock.
  // Stock can be negative for internal orders (backorders/deficits).
  await tx.product.update({
    where: { id: input.productId },
    data: {
      stock: { decrement: input.quantity },
      version: { increment: 1 },
      updatedAt: new Date(),
    },
  });

  const unitPrice = '0';
  const id = randomUUID();
  const lineTotal = new Prisma.Decimal(input.quantity).mul(new Prisma.Decimal(unitPrice)).toFixed(2);
  const poNumber = `PO-${id}`;

  const created = await tx.orderSheet.create({
    data: {
      id,
      productId: input.productId,
      quantity: input.quantity,
      unitPrice,
      stockSnapshot: product.stock,
      lineTotal,
      poNumber,
      notes: input.notes ?? null,
      createdBy: actor.id,
    },
    select: { id: true },
  });

  return getOrderSheet(tx, actor, created.id);
}

/**
 * All-or-nothing: deterministic sorted FOR UPDATE locks on products, atomic stock decrements,
 * one multi-row INSERT, and one read-back.
 * Deterministic primary-key lock ordering prevents deadlocks under high concurrency.
 */
export async function createOrderSheetBatch(tx: Tx, actor: Actor, input: CreateOrderSheetBatchInput) {
  const uniqueProductIds = Array.from(new Set(input.items.map((i) => i.productId))).sort();

  const productRows = await tx.$queryRaw<{ id: string; itemName: string; stock: Prisma.Decimal }[]>`
    SELECT id, item_name AS "itemName", stock
    FROM products
    WHERE id = ANY(${uniqueProductIds}::uuid[]) AND deleted_at IS NULL
    ORDER BY id ASC
    FOR UPDATE
  `;

  const byId = new Map(productRows.map((p) => [p.id, p]));
  const missing = uniqueProductIds.filter((id) => !byId.has(id));
  if (missing.length > 0) {
    throw unprocessable('PRODUCTS_UNAVAILABLE', 'Some products do not exist or were deleted', { productIds: missing });
  }

  // Aggregate quantities per product to perform atomic decrements
  const productQuantities = new Map<string, Prisma.Decimal>();
  for (const item of input.items) {
    const existing = productQuantities.get(item.productId) ?? new Prisma.Decimal(0);
    productQuantities.set(item.productId, existing.add(new Prisma.Decimal(item.quantity)));
  }

  // Atomically decrement stock per product (negative stock represents backorders/deficits)
  for (const [productId, totalQty] of productQuantities.entries()) {
    await tx.product.update({
      where: { id: productId },
      data: {
        stock: { decrement: totalQty },
        version: { increment: 1 },
        updatedAt: new Date(),
      },
    });
  }

  const values = input.items.map((item) => {
    const product = byId.get(item.productId);
    if (!product) throw new Error('unreachable: product snapshot missing');
    const unitPrice = '0';
    const id = randomUUID();
    const lineTotal = new Prisma.Decimal(item.quantity).mul(new Prisma.Decimal(unitPrice)).toFixed(2);
    const poNumber = `PO-${id}`;
    return {
      id,
      productId: item.productId,
      quantity: item.quantity,
      unitPrice,
      stockSnapshot: product.stock,
      lineTotal,
      poNumber,
      notes: item.notes ?? null,
      createdBy: actor.id,
    };
  });

  const inserted = await tx.orderSheet.createMany({ data: values });
  if (inserted.count !== values.length) {
    throw new Error(`Batch insert mismatch: expected ${values.length}, inserted ${inserted.count}`);
  }

  const insertedIds = values.map((v) => v.id);
  const rows = await tx.orderSheet.findMany({
    where: { id: { in: insertedIds } },
    select: orderSheetSelect,
  });

  const position = new Map<string, number>(insertedIds.map((id, index) => [id, index]));
  rows.sort((a, b) => (position.get(a.id) ?? 0) - (position.get(b.id) ?? 0));
  return { items: rows.map(serializeOrderSheet) };
}

export async function updateOrderSheet(actor: Actor, id: string, input: UpdateOrderSheetInput) {
  return withTx(async (tx) => {
    const row = await lockMutableOrderSheet(tx, actor, id, input.version);

    if (input.quantity !== undefined) {
      const diff = new Prisma.Decimal(input.quantity).sub(row.quantity);
      if (!diff.isZero()) {
        await tx.product.update({
          where: { id: row.productId },
          data: {
            stock: { decrement: diff },
            version: { increment: 1 },
            updatedAt: new Date(),
          },
        });
      }
    }

    await tx.orderSheet.update({
      where: { id },
      data: {
        ...(input.quantity !== undefined ? { quantity: input.quantity } : {}),
        ...(input.notes !== undefined ? { notes: input.notes } : {}),
        version: { increment: 1 },
        updatedAt: new Date(),
      },
    });
    return getOrderSheet(tx, actor, id);
  });
}

/**
 * Must run inside the caller's transaction (runIdempotent). The line leaves the pending queue and its
 * quantity is merged into the actor's open shortage request for the same product; both commit or neither.
 */
export async function moveOrderSheetToShortage(tx: Tx, actor: Actor, id: string, input: MoveToShortageInput) {
  const row = await lockMutableOrderSheet(tx, actor, id, input.version);
  const moved = await tx.orderSheet.update({
    where: { id },
    data: { status: 'shortage', version: { increment: 1 }, updatedAt: new Date() },
    select: { productId: true, quantity: true, notes: true },
  });

  // Because this item cannot be fulfilled from stock and was moved to shortages, restore the stock
  await tx.product.update({
    where: { id: moved.productId },
    data: {
      stock: { increment: moved.quantity },
      version: { increment: 1 },
      updatedAt: new Date(),
    },
  });

  const purchaseRequest = await createPurchaseRequest(tx, actor, {
    productId: moved.productId,
    quantity: moved.quantity.toFixed(2),
    notes: moved.notes ?? undefined,
  });

  return { orderSheet: await getOrderSheet(tx, actor, id), purchaseRequest };
}

/** Distinct authors of the current pending queue, for the manager's "Created by" filter. */
export async function listPendingCreators() {
  const items = await prisma.user.findMany({
    where: { orderSheets: { some: { status: 'pending', deletedAt: null } } },
    select: { id: true, email: true, role: true },
    orderBy: [{ email: 'asc' }, { id: 'asc' }],
  });
  return { items };
}

export async function softDeleteOrderSheet(actor: Actor, id: string, expectedVersion: number): Promise<void> {
  await withTx(async (tx) => {
    const row = await lockMutableOrderSheet(tx, actor, id, expectedVersion);
    await tx.orderSheet.update({
      where: { id },
      data: { deletedAt: new Date(), updatedAt: new Date(), version: { increment: 1 } },
    });

    // Atomically restore the stock back to the product
    await tx.product.update({
      where: { id: row.productId },
      data: {
        stock: { increment: row.quantity },
        version: { increment: 1 },
        updatedAt: new Date(),
      },
    });
  });
}
