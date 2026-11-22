import { Prisma } from '@prisma/client';
import { prisma, type Tx } from '../../db/client.js';
import { conflict, notFound } from '../../lib/errors.js';
import { decodeCursor, encodeCursor, keysetBeforeWhere, paginate, toPaginatedResponse } from '../../lib/pagination.js';
import type { CatalogRow, CreateProductInput, ListProductsQuery, UpdateProductInput } from './products.schemas.js';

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
  hasIssue: true,
  createdAt: true,
  updatedAt: true,
} satisfies Prisma.ProductSelect;

type RawProductRow = Prisma.ProductGetPayload<{ select: typeof productSelect }>;

const serializeProduct = (row: RawProductRow) => ({
  id: row.id,
  barcode: row.barcode,
  itemName: row.itemName,
  tradeName: row.tradeName,
  bonus: row.bonus,
  stock: row.stock.toFixed(2),
  version: row.version,
  hasIssue: row.hasIssue,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
});

const catalogKey = (row: { barcode?: string | null; itemName: string; tradeName?: string | null }): string =>
  `${row.barcode ?? ''}\u0000${row.itemName}\u0000${row.tradeName ?? ''}`;

export async function listProducts(query: ListProductsQuery) {
  const page = Math.max(1, query.page ?? 1);
  const limit = Math.max(1, Math.min(100, query.limit ?? 25));
  const skip = (page - 1) * limit;

  // When generic search 'q' is provided, use optimized raw SQL with multi-word tokenization,
  // pg_trgm fuzzy matching, and strict relevance ranking prioritizing trade_name over item_name.
  if (query.q) {
    const trimmedQ = query.q.trim();
    const tokens = trimmedQ.split(/\s+/).filter(Boolean);
    const compact = trimmedQ.replace(/\s+/g, '');
    const barcodeish = /^[A-Za-z0-9._-]+$/.test(compact);

    const prefixPattern = `${trimmedQ}%`;
    const barcodePattern = `${compact}%`;

    const tradeTokenClauses = tokens.map((t) => Prisma.sql`trade_name ILIKE ${`%${t}%`}`);
    const itemTokenClauses = tokens.map((t) => Prisma.sql`item_name ILIKE ${`%${t}%`}`);
    const combinedTokenClauses = tokens.map(
      (t) => Prisma.sql`(coalesce(trade_name, '') || ' ' || item_name) ILIKE ${`%${t}%`}`
    );

    const tradeTokensAnd = tradeTokenClauses.length > 0 ? Prisma.join(tradeTokenClauses, ' AND ') : Prisma.sql`TRUE`;
    const itemTokensAnd = itemTokenClauses.length > 0 ? Prisma.join(itemTokenClauses, ' AND ') : Prisma.sql`TRUE`;
    const combinedTokensAnd = combinedTokenClauses.length > 0 ? Prisma.join(combinedTokenClauses, ' AND ') : Prisma.sql`TRUE`;

    const barcodeCondition = barcodeish
      ? Prisma.sql`(barcode IS NOT NULL AND (barcode = ${trimmedQ} OR barcode ILIKE ${barcodePattern}))`
      : Prisma.sql`(barcode IS NOT NULL AND barcode = ${trimmedQ})`;

    const extraFilters: Prisma.Sql[] = [];
    if (query.itemName) extraFilters.push(Prisma.sql`item_name ILIKE ${`%${query.itemName}%`}`);
    if (query.tradeName) extraFilters.push(Prisma.sql`trade_name ILIKE ${`%${query.tradeName}%`}`);
    if (query.barcode) extraFilters.push(Prisma.sql`barcode = ${query.barcode}`);
    const extraFilterClause = extraFilters.length > 0 ? Prisma.sql`AND ${Prisma.join(extraFilters, ' AND ')}` : Prisma.empty;

    const rows = await prisma.$queryRaw<
      {
        id: string;
        barcode: string | null;
        itemName: string;
        tradeName: string | null;
        bonus: string | null;
        stock: Prisma.Decimal | string | number;
        version: number;
        hasIssue: boolean;
        createdAt: Date;
        updatedAt: Date;
        fullCount: bigint | number;
      }[]
    >`
      WITH ranked AS (
        SELECT
          id,
          barcode,
          item_name AS "itemName",
          trade_name AS "tradeName",
          bonus,
          stock,
          version,
          has_issue AS "hasIssue",
          created_at AS "createdAt",
          updated_at AS "updatedAt",
          similarity(coalesce(trade_name, ''), ${trimmedQ}) AS trade_sim,
          similarity(coalesce(item_name, ''), ${trimmedQ}) AS item_sim,
          CASE
            -- Tier 1 (Highest): Exact barcode match
            WHEN barcode IS NOT NULL AND barcode = ${trimmedQ} THEN 1
            ${barcodeish ? Prisma.sql`WHEN barcode IS NOT NULL AND barcode ILIKE ${barcodePattern} THEN 1.5` : Prisma.empty}

            -- Tier 2: trade_name starts with q (ILIKE 'q%') or exact match
            WHEN trade_name ILIKE ${prefixPattern} OR lower(trade_name) = lower(${trimmedQ}) THEN 2

            -- Tier 3: trade_name contains all search tokens (any order)
            WHEN (${tradeTokensAnd}) THEN 3

            -- Tier 4: trade_name fuzzy match via pg_trgm (similarity > 0.25)
            WHEN trade_name IS NOT NULL AND (similarity(trade_name, ${trimmedQ}) > 0.25 OR word_similarity(${trimmedQ}, trade_name) > 0.35) THEN 4

            -- Tier 5 (Fallback): item_name contains all tokens or fuzzy matches
            WHEN (${itemTokensAnd}) THEN 5
            WHEN item_name IS NOT NULL AND (similarity(item_name, ${trimmedQ}) > 0.25 OR word_similarity(${trimmedQ}, item_name) > 0.35) THEN 5.5
            WHEN (${combinedTokensAnd}) THEN 6

            ELSE 7
          END AS rank_tier
        FROM products
        WHERE deleted_at IS NULL
          AND (
            ${barcodeCondition}
            OR trade_name ILIKE ${prefixPattern}
            OR (${tradeTokensAnd})
            OR (trade_name IS NOT NULL AND (similarity(trade_name, ${trimmedQ}) > 0.25 OR word_similarity(${trimmedQ}, trade_name) > 0.35))
            OR (${itemTokensAnd})
            OR (item_name IS NOT NULL AND (similarity(item_name, ${trimmedQ}) > 0.25 OR word_similarity(${trimmedQ}, item_name) > 0.35))
            OR (${combinedTokensAnd})
          )
          ${extraFilterClause}
      )
      SELECT
        id,
        barcode,
        "itemName",
        "tradeName",
        bonus,
        stock,
        version,
        "hasIssue",
        "createdAt",
        "updatedAt",
        count(*) OVER() AS "fullCount"
      FROM ranked
      ORDER BY
        rank_tier ASC,
        greatest(trade_sim, word_similarity(${trimmedQ}, coalesce("tradeName", ''))) DESC,
        trade_sim DESC,
        item_sim DESC,
        "createdAt" DESC,
        id DESC
      LIMIT ${limit}
      OFFSET ${skip}
    `;

    const first = rows[0];
    const total = first ? Number(first.fullCount) : 0;
    const items = rows.map((r) => ({
      id: r.id,
      barcode: r.barcode,
      itemName: r.itemName,
      tradeName: r.tradeName,
      bonus: r.bonus,
      stock: new Prisma.Decimal(r.stock).toFixed(2),
      version: r.version,
      hasIssue: r.hasIssue,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
    }));

    return toPaginatedResponse(items, total, page, limit);
  }

  const andFilters: Prisma.ProductWhereInput[] = [{ deletedAt: null }];
  if (query.itemName) andFilters.push({ itemName: { contains: query.itemName, mode: 'insensitive' } });
  if (query.tradeName) andFilters.push({ tradeName: { contains: query.tradeName, mode: 'insensitive' } });
  if (query.barcode) andFilters.push({ barcode: query.barcode });

  const where: Prisma.ProductWhereInput = { AND: andFilters };

  if (query.cursor) {
    const cursor = decodeCursor(query.cursor);
    if (cursor) andFilters.push(keysetBeforeWhere(cursor));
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
export async function findProductsByBarcode(barcode: string) {
  const rows = await prisma.product.findMany({
    where: { barcode, deletedAt: null },
    select: productSelect,
    orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
    take: 50,
  });
  return rows.map(serializeProduct);
}

export async function getProduct(id: string) {
  const row = await prisma.product.findFirst({
    where: { id, deletedAt: null },
    select: productSelect,
  });
  if (!row) throw notFound('Product');
  return serializeProduct(row);
}

export async function createProduct(tx: Tx, input: CreateProductInput) {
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

export async function updateProduct(id: string, input: UpdateProductInput) {
  const { version, ...rest } = input;
  const where: Prisma.ProductWhereInput = { id, deletedAt: null };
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
  if (updated.count > 0) return getProduct(id);

  const current = await prisma.product.findFirst({
    where: { id, deletedAt: null },
    select: { version: true },
  });
  if (!current) throw notFound('Product');
  throw conflict('VERSION_CONFLICT', 'Product was modified by another request', { currentVersion: current.version });
}

export async function softDeleteProduct(id: string): Promise<void> {
  const deleted = await prisma.product.updateMany({
    where: { id, deletedAt: null },
    data: { deletedAt: new Date(), updatedAt: new Date(), version: { increment: 1 } },
  });
  if (deleted.count === 0) throw notFound('Product');
}

export interface ImportSummary {
  inserted: number;
  updated: number;
  total: number;
}

function chunk<T>(items: readonly T[], size: number): T[][] {
  const out: T[][] = [];
  for (let i = 0; i < items.length; i += size) out.push(items.slice(i, i + size));
  return out;
}

/**
 * Sequential catalog sync. Barcode is not unique: two Excel rows with the same barcode and
 * different names become two products. Identical (barcode, itemName, tradeName) lines last-write-win.
 */
export async function importProducts(tx: Tx, rows: CatalogRow[]): Promise<ImportSummary> {
  const lastByKey = new Map<string, CatalogRow>();
  for (const row of rows) lastByKey.set(catalogKey(row), row);
  const uniqueRows = [...lastByKey.values()];

  const barcodes = [...new Set(uniqueRows.map((r) => r.barcode).filter((b): b is string => Boolean(b)))];
  const existing: { id: string; barcode: string | null; itemName: string; tradeName: string | null }[] = [];
  if (barcodes.length > 0) {
    for (const part of chunk(barcodes, LOOKUP_CHUNK)) {
      const locked = await tx.$queryRaw<
        { id: string; barcode: string | null; itemName: string; tradeName: string | null }[]
      >`
        SELECT id, barcode, item_name AS "itemName", trade_name AS "tradeName"
        FROM products
        WHERE barcode IN (${Prisma.join(part)}) AND deleted_at IS NULL
        FOR UPDATE
      `;
      existing.push(...locked);
    }
  }

  const byKey = new Map<string, string>();
  for (const p of existing) {
    byKey.set(catalogKey({ barcode: p.barcode ?? '', itemName: p.itemName, tradeName: p.tradeName ?? '' }), p.id);
  }

  const toInsert: CatalogRow[] = [];
  const toUpdate: { id: string; row: CatalogRow }[] = [];
  for (const row of uniqueRows) {
    const id = byKey.get(catalogKey(row));
    if (id) toUpdate.push({ id, row });
    else toInsert.push(row);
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
    const tuples = part.map((u) => Prisma.sql`(${u.id}::uuid, ${u.row.itemName}, ${u.row.tradeName || null})`);
    await tx.$executeRaw`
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

/**
 * Toggles or updates the hasIssue boolean status for a product.
 */
export async function toggleProductIssue(id: string, explicitValue?: boolean) {
  const existing = await prisma.product.findUnique({
    where: { id },
    select: { id: true, hasIssue: true, deletedAt: true },
  });

  if (!existing || existing.deletedAt !== null) {
    throw notFound('Product');
  }

  const newStatus = typeof explicitValue === 'boolean' ? explicitValue : !existing.hasIssue;

  const updated = await prisma.product.update({
    where: { id },
    data: {
      hasIssue: newStatus,
      updatedAt: new Date(),
    },
    select: productSelect,
  });

  return serializeProduct(updated);
}
