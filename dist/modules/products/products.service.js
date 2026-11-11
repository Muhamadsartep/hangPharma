import { Prisma } from '@prisma/client';
import { prisma } from '../../db/client.js';
import { conflict, notFound } from '../../lib/errors.js';
import { decodeCursor, encodeCursor, keysetBeforeWhere, paginate, toPaginatedResponse } from '../../lib/pagination.js';
const UPSERT_CHUNK = 500;
const LOOKUP_CHUNK = 100;
const productSelect = {
    id: true,
    barcode: true,
    itemName: true,
    tradeName: true,
    bonus: true,
    stock: true,
    version: true,
    createdAt: true,
    updatedAt: true,
};
const serializeProduct = (row) => ({
    id: row.id,
    barcode: row.barcode,
    itemName: row.itemName,
    tradeName: row.tradeName,
    bonus: row.bonus,
    stock: row.stock.toFixed(2),
    version: row.version,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
});
const catalogKey = (row) => `${row.barcode ?? ''}\u0000${row.itemName}\u0000${row.tradeName ?? ''}`;
export async function listProducts(query) {
    const andFilters = [{ deletedAt: null }];
    if (query.q) {
        const compact = query.q.replace(/\s+/g, '');
        const barcodeish = /^[A-Za-z0-9._-]+$/.test(compact);
        andFilters.push({
            OR: [
                { itemName: { contains: query.q, mode: 'insensitive' } },
                { tradeName: { contains: query.q, mode: 'insensitive' } },
                ...(barcodeish ? [{ barcode: { startsWith: compact, mode: 'insensitive' } }] : []),
            ],
        });
    }
    if (query.itemName)
        andFilters.push({ itemName: { contains: query.itemName, mode: 'insensitive' } });
    if (query.tradeName)
        andFilters.push({ tradeName: { contains: query.tradeName, mode: 'insensitive' } });
    if (query.barcode)
        andFilters.push({ barcode: query.barcode });
    const page = Math.max(1, query.page ?? 1);
    const limit = Math.max(1, Math.min(100, query.limit ?? 25));
    const skip = (page - 1) * limit;
    const where = { AND: andFilters };
    if (query.cursor) {
        const cursor = decodeCursor(query.cursor);
        if (cursor)
            andFilters.push(keysetBeforeWhere(cursor));
        const [total, rows] = await Promise.all([
            prisma.product.count({ where }),
            prisma.product.findMany({
                where: { AND: andFilters },
                select: productSelect,
                orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
                take: limit + 1,
            }),
        ]);
        const paginated = paginate(rows.map(serializeProduct), limit);
        return {
            items: paginated.items,
            total,
            page,
            limit,
            totalPages: Math.ceil(total / limit),
            nextCursor: paginated.nextCursor,
        };
    }
    const [total, rows] = await Promise.all([
        prisma.product.count({ where }),
        prisma.product.findMany({
            where,
            select: productSelect,
            orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
            skip,
            take: limit,
        }),
    ]);
    return toPaginatedResponse(rows.map(serializeProduct), total, page, limit);
}
/** Every active product with this barcode. Never assume uniqueness. */
export async function findProductsByBarcode(barcode) {
    const rows = await prisma.product.findMany({
        where: { barcode, deletedAt: null },
        select: productSelect,
        orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
        take: 50,
    });
    return rows.map(serializeProduct);
}
export async function getProduct(id) {
    const row = await prisma.product.findFirst({
        where: { id, deletedAt: null },
        select: productSelect,
    });
    if (!row)
        throw notFound('Product');
    return serializeProduct(row);
}
export async function createProduct(tx, input) {
    const row = await tx.product.create({
        data: {
            itemName: input.itemName,
            stock: input.stock ?? '0',
            tradeName: input.tradeName ?? null,
            barcode: input.barcode ?? null,
            bonus: input.bonus ?? null,
        },
        select: productSelect,
    });
    return serializeProduct(row);
}
export async function updateProduct(id, input) {
    const { version, ...rest } = input;
    const where = { id, deletedAt: null };
    if (version !== undefined) {
        where.version = version;
    }
    const updated = await prisma.product.updateMany({
        where,
        data: {
            ...(rest.itemName !== undefined ? { itemName: rest.itemName } : {}),
            ...(rest.stock !== undefined ? { stock: rest.stock } : {}),
            ...(rest.tradeName !== undefined ? { tradeName: rest.tradeName } : {}),
            ...(rest.barcode !== undefined ? { barcode: rest.barcode } : {}),
            ...(rest.bonus !== undefined ? { bonus: rest.bonus } : {}),
            version: { increment: 1 },
            updatedAt: new Date(),
        },
    });
    if (updated.count > 0)
        return getProduct(id);
    const current = await prisma.product.findFirst({
        where: { id, deletedAt: null },
        select: { version: true },
    });
    if (!current)
        throw notFound('Product');
    throw conflict('VERSION_CONFLICT', 'Product was modified by another request', { currentVersion: current.version });
}
export async function softDeleteProduct(id) {
    const deleted = await prisma.product.updateMany({
        where: { id, deletedAt: null },
        data: { deletedAt: new Date(), updatedAt: new Date(), version: { increment: 1 } },
    });
    if (deleted.count === 0)
        throw notFound('Product');
}
function chunk(items, size) {
    const out = [];
    for (let i = 0; i < items.length; i += size)
        out.push(items.slice(i, i + size));
    return out;
}
/**
 * Sequential catalog sync. Barcode is not unique: two Excel rows with the same barcode and
 * different names become two products. Identical (barcode, itemName, tradeName) lines last-write-win.
 */
export async function importProducts(tx, rows) {
    const lastByKey = new Map();
    for (const row of rows)
        lastByKey.set(catalogKey(row), row);
    const uniqueRows = [...lastByKey.values()];
    const barcodes = [...new Set(uniqueRows.map((r) => r.barcode).filter((b) => Boolean(b)))];
    const existing = [];
    if (barcodes.length > 0) {
        for (const part of chunk(barcodes, LOOKUP_CHUNK)) {
            const locked = await tx.$queryRaw `
        SELECT id, barcode, item_name AS "itemName", trade_name AS "tradeName"
        FROM products
        WHERE barcode IN (${Prisma.join(part)}) AND deleted_at IS NULL
        FOR UPDATE
      `;
            existing.push(...locked);
        }
    }
    const byKey = new Map();
    for (const p of existing) {
        byKey.set(catalogKey({ barcode: p.barcode ?? '', itemName: p.itemName, tradeName: p.tradeName ?? '' }), p.id);
    }
    const toInsert = [];
    const toUpdate = [];
    for (const row of uniqueRows) {
        const id = byKey.get(catalogKey(row));
        if (id)
            toUpdate.push({ id, row });
        else
            toInsert.push(row);
    }
    for (const part of chunk(toInsert, UPSERT_CHUNK)) {
        await tx.product.createMany({
            data: part.map((r) => ({
                barcode: r.barcode || null,
                itemName: r.itemName,
                tradeName: r.tradeName || null,
                bonus: r.bonus || null,
                stock: r.stock || '0',
            })),
        });
    }
    for (const part of chunk(toUpdate, UPSERT_CHUNK)) {
        const tuples = part.map((u) => Prisma.sql `(${u.id}::uuid, ${u.row.itemName}, ${u.row.tradeName || null})`);
        await tx.$executeRaw `
      UPDATE products AS p
      SET
        item_name = u.item_name,
        trade_name = u.trade_name,
        updated_at = now(),
        version = p.version + 1
      FROM (VALUES ${Prisma.join(tuples, ', ')}) AS u(id, item_name, trade_name)
      WHERE p.id = u.id AND p.deleted_at IS NULL
    `;
    }
    return { inserted: toInsert.length, updated: toUpdate.length, total: rows.length };
}
