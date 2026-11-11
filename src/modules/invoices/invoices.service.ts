import { Prisma } from '@prisma/client';
import { prisma, type Tx } from '../../db/client.js';
import { INVOICE_SERIES } from '../../db/types.js';
import { conflict, notFound } from '../../lib/errors.js';
import { isPrivileged, type Actor } from '../../lib/http.js';
import { decodeCursor, keysetBeforeWhere, paginate, toPaginatedResponse } from '../../lib/pagination.js';
import type { GenerateInvoiceInput, ListInvoicesQuery } from './invoices.schemas.js';

const invoiceSelect = {
  id: true,
  series: true,
  invoiceNumber: true,
  total: true,
  lineCount: true,
  createdBy: true,
  createdAt: true,
} satisfies Prisma.InvoiceSelect;

type RawInvoiceRow = Prisma.InvoiceGetPayload<{ select: typeof invoiceSelect }>;

const serializeInvoice = (row: RawInvoiceRow) => ({
  id: row.id,
  series: row.series,
  invoiceNumber: Number(row.invoiceNumber),
  total: row.total.toFixed(2),
  lineCount: row.lineCount,
  createdBy: row.createdBy,
  createdAt: row.createdAt,
});

async function lockPendingOrderSheets(tx: Tx, actor: Actor, input: GenerateInvoiceInput): Promise<string[]> {
  const actorFilter = isPrivileged(actor) ? Prisma.empty : Prisma.sql`AND created_by = ${actor.id}::uuid`;

  if (input.mode === 'selected') {
    const locked = await tx.$queryRaw<{ id: string }[]>`
      SELECT id
      FROM order_sheets
      WHERE status = 'pending'
        AND deleted_at IS NULL
        ${actorFilter}
        AND id = ANY(${input.orderSheetIds}::uuid[])
      ORDER BY id ASC
      FOR UPDATE SKIP LOCKED
    `;
    const lockedIds = locked.map((r) => r.id);

    if (lockedIds.length !== input.orderSheetIds.length) {
      const got = new Set(lockedIds);
      throw conflict(
        'ORDER_SHEETS_UNAVAILABLE',
        'Some order sheets are already invoiced, deleted, inaccessible, or locked by another invoice in progress',
        { orderSheetIds: input.orderSheetIds.filter((id) => !got.has(id)) },
      );
    }
    return lockedIds;
  }

  const locked = await tx.$queryRaw<{ id: string }[]>`
    SELECT id
    FROM order_sheets
    WHERE status = 'pending'
      AND deleted_at IS NULL
      ${actorFilter}
    ORDER BY created_at ASC, id ASC
    LIMIT ${input.limit}
    FOR UPDATE SKIP LOCKED
  `;
  if (locked.length === 0) throw conflict('NO_PENDING_ORDER_SHEETS', 'No unlocked pending order sheets available');
  return locked.map((r) => r.id);
}

/**
 * Locks the series row and returns the next gapless number. The row lock is held until COMMIT/ROLLBACK,
 * so a rolled-back transaction never consumes a number. Call as late as possible in the transaction:
 * this lock serialises every invoice in the series.
 */
async function allocateInvoiceNumber(tx: Tx, series: string): Promise<bigint> {
  const [current] = await tx.$queryRaw<{ counter: bigint }[]>`
    SELECT counter FROM invoice_sequences WHERE series = ${series} FOR UPDATE
  `;
  if (!current) throw new Error(`Invoice series "${series}" is not seeded in invoice_sequences`);

  const next = await tx.invoiceSequence.update({
    where: { series },
    data: { counter: { increment: 1n }, updatedAt: new Date() },
    select: { counter: true },
  });
  if (next.counter !== BigInt(current.counter) + 1n) {
    throw new Error(`Invoice sequence invariant violated for series "${series}"`);
  }
  return next.counter;
}

/**
 * Must run inside the caller's transaction (runIdempotent). Lock order is fixed to avoid deadlocks:
 * order_sheets rows (SKIP LOCKED) -> invoice_sequences row. Money is summed in PostgreSQL numeric only.
 */
export async function generateInvoice(tx: Tx, actor: Actor, input: GenerateInvoiceInput) {
  const lockedIds = await lockPendingOrderSheets(tx, actor, input);

  const [aggregate] = await tx.$queryRaw<{ total: Prisma.Decimal }[]>`
    SELECT coalesce(sum(line_total), 0)::numeric(15,2) AS total
    FROM order_sheets
    WHERE id = ANY(${lockedIds}::uuid[])
  `;
  if (!aggregate) throw new Error('Invoice aggregate returned no row');

  const invoiceNumber = await allocateInvoiceNumber(tx, INVOICE_SERIES);

  const invoice = await tx.invoice.create({
    data: {
      series: INVOICE_SERIES,
      invoiceNumber,
      total: aggregate.total,
      lineCount: lockedIds.length,
      createdBy: actor.id,
    },
    select: invoiceSelect,
  });

  const updated = await tx.orderSheet.updateMany({
    where: { id: { in: lockedIds }, status: 'pending', deletedAt: null },
    data: {
      status: 'invoiced',
      invoiceId: invoice.id,
      version: { increment: 1 },
      updatedAt: new Date(),
    },
  });

  if (updated.count !== lockedIds.length) {
    throw new Error(`Invariant violated: locked ${lockedIds.length} order sheets, updated ${updated.count}`);
  }

  return { ...serializeInvoice(invoice), orderSheetIds: lockedIds };
}

const invoiceVisibleTo = (actor: Actor): Prisma.InvoiceWhereInput =>
  isPrivileged(actor) ? {} : { createdBy: actor.id };

export async function getInvoice(actor: Actor, id: string) {
  const invoice = await prisma.invoice.findFirst({
    where: { AND: [{ id }, invoiceVisibleTo(actor)] },
    select: invoiceSelect,
  });
  if (!invoice) throw notFound('Invoice');

  const rawLines = await prisma.orderSheet.findMany({
    where: { invoiceId: id },
    select: {
      id: true,
      productId: true,
      quantity: true,
      unitPrice: true,
      stockSnapshot: true,
      lineTotal: true,
      product: {
        select: {
          barcode: true,
          itemName: true,
          tradeName: true,
        },
      },
    },
    orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
  });

  const lines = rawLines.map((l) => ({
    orderSheetId: l.id,
    productId: l.productId,
    productSku: l.product.barcode ?? '',
    productBarcode: l.product.barcode,
    productItemName: l.product.itemName,
    productTradeName: l.product.tradeName,
    quantity: l.quantity.toFixed(2),
    unitPrice: l.unitPrice.toFixed(2),
    stockSnapshot: l.stockSnapshot.toFixed(2),
    lineTotal: l.lineTotal.toFixed(2),
  }));

  return { ...serializeInvoice(invoice), lines };
}

export async function listInvoices(actor: Actor, query: ListInvoicesQuery) {
  const page = Math.max(1, query.page ?? 1);
  const limit = Math.max(1, Math.min(100, query.limit ?? 10));
  const skip = (page - 1) * limit;

  const where: Prisma.InvoiceWhereInput = invoiceVisibleTo(actor);

  const [total, rows] = await Promise.all([
    prisma.invoice.count({ where }),
    prisma.invoice.findMany({
      where,
      select: invoiceSelect,
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      skip,
      take: limit,
    }),
  ]);

  return toPaginatedResponse(rows.map(serializeInvoice), total, page, limit);
}
