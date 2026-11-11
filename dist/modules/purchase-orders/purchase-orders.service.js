import fs from 'node:fs';
import path from 'node:path';
import { prisma } from '../../db/client.js';
import { PURCHASE_ORDER_SERIES } from '../../db/types.js';
import { conflict, notFound, unprocessable } from '../../lib/errors.js';
import { decodeCursor, keysetBeforeWhere, paginate, toPaginatedResponse } from '../../lib/pagination.js';
const orderSelect = {
    id: true,
    series: true,
    sequence: true,
    poNumber: true,
    status: true,
    receiptImageUrl: true,
    sourceReceiptNo: true,
    supplierId: true,
    supplierName: true,
    supplierContact: true,
    supplierAddress: true,
    notes: true,
    lineCount: true,
    createdAt: true,
    creator: {
        select: {
            id: true,
            email: true,
            role: true,
        },
    },
};
const serializeOrder = (row) => ({
    id: row.id,
    series: row.series,
    sequence: Number(row.sequence),
    poNumber: row.poNumber,
    status: row.status,
    receiptImageUrl: row.receiptImageUrl,
    sourceReceiptNo: row.sourceReceiptNo,
    supplierId: row.supplierId,
    supplierName: row.supplierName,
    supplierContact: row.supplierContact,
    supplierAddress: row.supplierAddress,
    notes: row.notes,
    lineCount: row.lineCount,
    createdBy: row.creator,
    createdAt: row.createdAt,
});
/**
 * Gapless per-series counter. The upsert row-locks the series until COMMIT, so a rolled-back PO never
 * consumes a number. Called after request locks to keep a fixed lock order: requests -> sequence row.
 */
async function allocatePoSequence(tx) {
    const row = await tx.invoiceSequence.upsert({
        where: { series: PURCHASE_ORDER_SERIES },
        create: { series: PURCHASE_ORDER_SERIES, counter: 1n },
        update: { counter: { increment: 1n }, updatedAt: new Date() },
        select: { counter: true },
    });
    return row.counter;
}
export async function getPurchaseOrder(conn, id) {
    const order = await conn.purchaseOrder.findUnique({
        where: { id },
        select: orderSelect,
    });
    if (!order)
        throw notFound('Purchase order');
    const rawLines = await conn.purchaseOrderLine.findMany({
        where: { purchaseOrderId: id },
        select: {
            id: true,
            itemId: true,
            sku: true,
            barcode: true,
            itemName: true,
            tradeName: true,
            quantity: true,
            requestCount: true,
            isReceived: true,
            item: { select: { bonus: true } },
        },
        orderBy: [{ itemName: 'asc' }, { id: 'asc' }],
    });
    const lines = rawLines.map((l) => ({
        id: l.id,
        productId: l.itemId,
        sku: l.sku,
        barcode: l.barcode,
        itemName: l.itemName,
        tradeName: l.tradeName,
        bonus: l.item?.bonus ?? null,
        quantity: l.quantity.toFixed(2),
        requestCount: l.requestCount,
        isReceived: l.isReceived,
    }));
    return { ...serializeOrder(order), lines };
}
export async function listPurchaseOrders(query) {
    const page = Math.max(1, query.page ?? 1);
    const limit = Math.max(1, Math.min(100, query.limit ?? 10));
    const skip = (page - 1) * limit;
    const andFilters = [];
    if (query.from) {
        const fromDate = new Date(query.from);
        if (!Number.isNaN(fromDate.getTime())) {
            andFilters.push({ createdAt: { gte: fromDate } });
        }
    }
    if (query.to) {
        const toDate = new Date(query.to);
        if (!Number.isNaN(toDate.getTime())) {
            // If a simple date YYYY-MM-DD was provided, include the full end day up to 23:59:59.999
            if (query.to.length === 10) {
                toDate.setHours(23, 59, 59, 999);
            }
            andFilters.push({ createdAt: { lte: toDate } });
        }
    }
    if (query.status) {
        andFilters.push({ status: query.status });
    }
    else if (query.tab === 'PENDING') {
        andFilters.push({ status: { in: ['PENDING', 'PARTIAL'] } });
    }
    else if (query.tab === 'COMPLETED') {
        andFilters.push({ status: 'COMPLETED' });
    }
    const where = andFilters.length > 0 ? { AND: andFilters } : undefined;
    const [total, rows] = await Promise.all([
        prisma.purchaseOrder.count({ where }),
        prisma.purchaseOrder.findMany({
            where,
            select: orderSelect,
            orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
            skip,
            take: limit,
        }),
    ]);
    return toPaginatedResponse(rows.map(serializeOrder), total, page, limit);
}
/**
 * Must run inside the caller's transaction (runIdempotent). Lock order: supplier (SHARE) ->
 * requests (UPDATE, id order) -> sequence row. Quantities are aggregated in PostgreSQL numeric only.
 */
export async function createPurchaseOrder(tx, actor, input) {
    const [supplier] = await tx.$queryRaw `
    SELECT id, name, contact_info AS "contactInfo", address
    FROM suppliers
    WHERE id = ${input.supplierId}::uuid AND deleted_at IS NULL
    FOR SHARE
  `;
    if (!supplier)
        throw unprocessable('SUPPLIER_UNAVAILABLE', 'Supplier does not exist or was deleted');
    const locked = await tx.$queryRaw `
    SELECT id
    FROM purchase_requests
    WHERE id = ANY(${input.requestIds}::uuid[]) AND status = 'Pending'
    ORDER BY id ASC
    FOR UPDATE
  `;
    if (locked.length !== input.requestIds.length) {
        const got = new Set(locked.map((r) => r.id));
        throw conflict('REQUESTS_UNAVAILABLE', 'Some requests are no longer pending; refresh and retry', {
            requestIds: input.requestIds.filter((id) => !got.has(id)),
        });
    }
    const lockedIds = locked.map((r) => r.id);
    const aggregated = await tx.$queryRaw `
    SELECT
      p.id AS "itemId",
      COALESCE(p.barcode, '') AS sku,
      p.barcode,
      p.item_name AS "itemName",
      p.trade_name AS "tradeName",
      sum(pr.quantity)::numeric(15,2) AS quantity,
      count(*)::int AS "requestCount"
    FROM purchase_requests pr
    INNER JOIN products p ON p.id = pr.product_id
    WHERE pr.id = ANY(${lockedIds}::uuid[])
    GROUP BY p.id, p.barcode, p.item_name, p.trade_name
    ORDER BY p.item_name ASC
  `;
    const sequence = await allocatePoSequence(tx);
    const order = await tx.purchaseOrder.create({
        data: {
            series: PURCHASE_ORDER_SERIES,
            sequence,
            supplierId: supplier.id,
            supplierName: supplier.name,
            supplierContact: supplier.contactInfo,
            supplierAddress: supplier.address,
            notes: input.notes ?? null,
            lineCount: aggregated.length,
            createdBy: actor.id,
        },
        select: { id: true },
    });
    await tx.purchaseOrderLine.createMany({
        data: aggregated.map((line) => ({
            purchaseOrderId: order.id,
            itemId: line.itemId,
            sku: line.sku,
            barcode: line.barcode,
            itemName: line.itemName,
            tradeName: line.tradeName,
            quantity: line.quantity,
            requestCount: line.requestCount,
        })),
    });
    const updated = await tx.purchaseRequest.updateMany({
        where: { id: { in: lockedIds }, status: 'Pending' },
        data: {
            status: 'Ordered',
            purchaseOrderId: order.id,
            version: { increment: 1 },
            updatedAt: new Date(),
        },
    });
    if (updated.count !== lockedIds.length) {
        throw new Error(`Invariant violated: locked ${lockedIds.length} requests, updated ${updated.count}`);
    }
    return { ...(await getPurchaseOrder(tx, order.id)), requestIds: lockedIds };
}
/**
 * Receive or unreceive a purchase order line item within a transaction.
 * Atomically increments/decrements the product stock and updates the PO status:
 * - If all lines received -> 'COMPLETED'
 * - If some lines received -> 'PARTIAL'
 * - If zero lines received -> 'PENDING'
 */
export async function receivePurchaseOrderLine(tx, orderId, lineId, isReceived, sourceReceiptNo) {
    const po = await tx.purchaseOrder.findUnique({
        where: { id: orderId },
        select: { id: true, status: true },
    });
    if (!po)
        throw notFound('Purchase order');
    if (sourceReceiptNo !== undefined) {
        await tx.purchaseOrder.update({
            where: { id: orderId },
            data: { sourceReceiptNo: sourceReceiptNo || null },
        });
    }
    const line = await tx.purchaseOrderLine.findFirst({
        where: { id: lineId, purchaseOrderId: orderId },
        select: {
            id: true,
            itemId: true,
            quantity: true,
            isReceived: true,
        },
    });
    if (!line)
        throw notFound('Purchase order line');
    if (line.isReceived !== isReceived) {
        // Acquire exclusive row lock on the product to serialize concurrent stock mutations
        await tx.$queryRaw `
      SELECT id FROM products
      WHERE id = ${line.itemId}::uuid
      FOR UPDATE
    `;
        if (isReceived) {
            // Goods arrived: atomically increment product stock
            await tx.product.update({
                where: { id: line.itemId },
                data: {
                    stock: { increment: line.quantity },
                    version: { increment: 1 },
                },
            });
        }
        else {
            // Revert/undo receiving: atomically decrement product stock
            await tx.product.update({
                where: { id: line.itemId },
                data: {
                    stock: { decrement: line.quantity },
                    version: { increment: 1 },
                },
            });
        }
        await tx.purchaseOrderLine.update({
            where: { id: lineId },
            data: { isReceived },
        });
    }
    // Evaluate overall PO status across all lines
    const allLines = await tx.purchaseOrderLine.findMany({
        where: { purchaseOrderId: orderId },
        select: { isReceived: true },
    });
    const totalCount = allLines.length;
    const receivedCount = allLines.filter((l) => l.isReceived).length;
    let newStatus;
    if (totalCount > 0 && receivedCount === totalCount) {
        newStatus = 'COMPLETED';
    }
    else if (receivedCount > 0) {
        newStatus = 'PARTIAL';
    }
    else {
        newStatus = 'PENDING';
    }
    if (po.status !== newStatus) {
        await tx.purchaseOrder.update({
            where: { id: orderId },
            data: { status: newStatus },
        });
    }
    return getPurchaseOrder(tx, orderId);
}
export async function updatePurchaseOrderReceipt(conn, id, receiptImageUrl) {
    const po = await conn.purchaseOrder.findUnique({
        where: { id },
        select: { id: true, receiptImageUrl: true },
    });
    if (!po)
        throw notFound('Purchase order');
    if (po.receiptImageUrl && po.receiptImageUrl.startsWith('/uploads/receipts/')) {
        const oldPath = path.resolve(process.cwd(), po.receiptImageUrl.slice(1));
        if (fs.existsSync(oldPath)) {
            try {
                fs.unlinkSync(oldPath);
            }
            catch {
                // ignore
            }
        }
    }
    await conn.purchaseOrder.update({
        where: { id },
        data: { receiptImageUrl },
    });
    return getPurchaseOrder(conn, id);
}
export async function deletePurchaseOrderReceipt(conn, id) {
    const po = await conn.purchaseOrder.findUnique({
        where: { id },
        select: { id: true, receiptImageUrl: true },
    });
    if (!po)
        throw notFound('Purchase order');
    if (po.receiptImageUrl && po.receiptImageUrl.startsWith('/uploads/receipts/')) {
        const oldPath = path.resolve(process.cwd(), po.receiptImageUrl.slice(1));
        if (fs.existsSync(oldPath)) {
            try {
                fs.unlinkSync(oldPath);
            }
            catch {
                // ignore
            }
        }
    }
    await conn.purchaseOrder.update({
        where: { id },
        data: { receiptImageUrl: null },
    });
    return getPurchaseOrder(conn, id);
}
export async function updatePurchaseOrderSourceReceipt(conn, id, sourceReceiptNo) {
    const po = await conn.purchaseOrder.findUnique({
        where: { id },
        select: { id: true },
    });
    if (!po)
        throw notFound('Purchase order');
    await conn.purchaseOrder.update({
        where: { id },
        data: { sourceReceiptNo: sourceReceiptNo ? sourceReceiptNo.trim() : null },
    });
    return getPurchaseOrder(conn, id);
}
