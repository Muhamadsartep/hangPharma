import type { Prisma } from '@prisma/client';
import { prisma, withTx, type Conn, type Tx } from '../../db/client.js';
import type { PurchaseRequestStatus } from '../../db/types.js';
import { conflict, notFound, unprocessable } from '../../lib/errors.js';
import { isPrivileged, type Actor } from '../../lib/http.js';
import { decodeCursor, keysetBeforeWhere, paginate, toPaginatedResponse } from '../../lib/pagination.js';
import type { CreatePurchaseRequestInput, ListPurchaseRequestsQuery } from './purchase-requests.schemas.js';

const requestSelect = {
  id: true,
  productId: true,
  quantity: true,
  notes: true,
  status: true,
  purchaseOrderId: true,
  version: true,
  createdAt: true,
  updatedAt: true,
  product: {
    select: {
      barcode: true,
      itemName: true,
      tradeName: true,
      bonus: true,
      stock: true,
    },
  },
  requester: {
    select: {
      id: true,
      email: true,
      role: true,
    },
  },
} satisfies Prisma.PurchaseRequestSelect;

type RawPurchaseRequestRow = Prisma.PurchaseRequestGetPayload<{ select: typeof requestSelect }>;

const serializeRequest = (row: RawPurchaseRequestRow) => ({
  id: row.id,
  productId: row.productId,
  productSku: row.product.barcode ?? '',
  productBarcode: row.product.barcode,
  productItemName: row.product.itemName,
  productTradeName: row.product.tradeName,
  productBonus: row.product.bonus ?? null,
  productStock: row.product.stock.toFixed(2),
  quantity: row.quantity.toFixed(2),
  notes: row.notes,
  status: row.status,
  purchaseOrderId: row.purchaseOrderId,
  requestedBy: row.requester,
  version: row.version,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
});

const visibleTo = (actor: Actor): Prisma.PurchaseRequestWhereInput =>
  isPrivileged(actor) ? {} : { requestedBy: actor.id };

async function readRequest(conn: Conn, actor: Actor, id: string) {
  const row = await conn.purchaseRequest.findFirst({
    where: { AND: [{ id }, visibleTo(actor)] },
    select: requestSelect,
  });
  if (!row) throw notFound('Purchase request');
  return serializeRequest(row);
}

export async function listPurchaseRequests(actor: Actor, query: ListPurchaseRequestsQuery) {
  const page = Math.max(1, query.page ?? 1);
  const limit = Math.max(1, Math.min(100, query.limit ?? 10));
  const skip = (page - 1) * limit;

  const andFilters: Prisma.PurchaseRequestWhereInput[] = [visibleTo(actor)];
  if (query.mine) andFilters.push({ requestedBy: actor.id });
  if (query.status) andFilters.push({ status: query.status });
  if (query.from) {
    const fromDate = new Date(query.from);
    if (!Number.isNaN(fromDate.getTime())) {
      andFilters.push({ createdAt: { gte: fromDate } });
    }
  }
  if (query.to) {
    const toDate = new Date(query.to);
    if (!Number.isNaN(toDate.getTime())) {
      if (query.to.length === 10) {
        toDate.setHours(23, 59, 59, 999);
      }
      andFilters.push({ createdAt: { lte: toDate } });
    }
  }

  const where: Prisma.PurchaseRequestWhereInput = { AND: andFilters };

  const [total, rows] = await Promise.all([
    prisma.purchaseRequest.count({ where }),
    prisma.purchaseRequest.findMany({
      where,
      select: requestSelect,
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      skip,
      take: limit,
    }),
  ]);

  return toPaginatedResponse(rows.map(serializeRequest), total, page, limit);
}

/**
 * Adding a product the requester already has open merges into that request (quantity is summed in
 * PostgreSQL numeric). The partial unique index makes this race-free across concurrent adds.
 */
export async function createPurchaseRequest(tx: Tx, actor: Actor, input: CreatePurchaseRequestInput) {
  const [product] = await tx.$queryRaw<{ id: string }[]>`
    SELECT id FROM products WHERE id = ${input.productId}::uuid AND deleted_at IS NULL FOR SHARE
  `;
  if (!product) throw unprocessable('PRODUCT_UNAVAILABLE', 'Product does not exist or was deleted');

  const notes = input.notes ?? null;
  const [row] = await tx.$queryRaw<{ id: string }[]>`
    INSERT INTO purchase_requests (product_id, quantity, notes, requested_by)
    VALUES (${input.productId}::uuid, ${input.quantity}::numeric(15,2), ${notes}, ${actor.id}::uuid)
    ON CONFLICT (product_id, requested_by) WHERE status = 'Pending'
    DO UPDATE SET
      quantity = purchase_requests.quantity + EXCLUDED.quantity,
      notes = coalesce(EXCLUDED.notes, purchase_requests.notes),
      version = purchase_requests.version + 1,
      updated_at = now()
    RETURNING id
  `;
  if (!row) throw new Error('Purchase request upsert returned no row');

  return readRequest(tx, actor, row.id);
}

/** Requesters may cancel their own pending requests; managers may cancel any pending request. */
export async function cancelPurchaseRequest(actor: Actor, id: string, version: number) {
  return withTx(async (tx) => {
    const [row] = await tx.$queryRaw<
      { status: PurchaseRequestStatus; version: number; requestedBy: string }[]
    >`
      SELECT status, version, requested_by AS "requestedBy"
      FROM purchase_requests
      WHERE id = ${id}::uuid
      FOR UPDATE NOWAIT
    `;

    if (!row || (!isPrivileged(actor) && row.requestedBy !== actor.id)) throw notFound('Purchase request');
    if (row.status !== 'Pending') {
      throw conflict('REQUEST_NOT_PENDING', `Request is already ${row.status}`);
    }
    if (row.version !== version) {
      throw conflict('VERSION_CONFLICT', 'Purchase request was modified by another request', {
        currentVersion: row.version,
      });
    }

    await tx.purchaseRequest.update({
      where: { id },
      data: { status: 'Cancelled', version: { increment: 1 }, updatedAt: new Date() },
    });

    return readRequest(tx, actor, id);
  });
}
