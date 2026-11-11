import { Prisma } from '@prisma/client';
import { z } from 'zod';
import { prisma, withTx, type Tx } from '../../db/client.js';
import { badRequest, conflict, notFound } from '../../lib/errors.js';
import type {
  CreateSupplierInput,
  ListSuppliersQuery,
  SupplierImportRow,
  UpdateSupplierInput,
} from './suppliers.schemas.js';

/** Dropdown source; suppliers are a short reference list. */
const MAX_SUPPLIER_OPTIONS = 2000;
const IMPORT_CHUNK = 500;

const supplierSelect = {
  id: true,
  name: true,
  contactInfo: true,
  address: true,
  version: true,
  createdAt: true,
  updatedAt: true,
} satisfies Prisma.SupplierSelect;

const cursorSchema = z.object({ n: z.string().max(255), id: z.uuid() });
type NameCursor = z.infer<typeof cursorSchema>;

const encodeCursor = (c: NameCursor): string => Buffer.from(JSON.stringify(c), 'utf8').toString('base64url');

function decodeCursor(raw: string | undefined): NameCursor | null {
  if (!raw) return null;
  try {
    return cursorSchema.parse(JSON.parse(Buffer.from(raw, 'base64url').toString('utf8')));
  } catch {
    throw badRequest('INVALID_CURSOR', 'Malformed pagination cursor');
  }
}

const escapeLike = (s: string): string => s.replace(/[\\%_]/g, '\\$&');

interface SupplierListRow {
  id: string;
  name: string;
  contactInfo: string | null;
  address: string | null;
  version: number;
  createdAt: Date;
  updatedAt: Date;
  sortName: string;
}

/** Alphabetical keyset pagination on (lower(name), id); served by the lower(name) unique index. */
export async function listSuppliers(query: ListSuppliersQuery) {
  const cursor = decodeCursor(query.cursor);
  const searchClause = query.q
    ? (() => {
        const like = `%${escapeLike(query.q)}%`;
        return Prisma.sql`AND (name ILIKE ${like} OR contact_info ILIKE ${like} OR address ILIKE ${like})`;
      })()
    : Prisma.empty;
  const cursorClause = cursor
    ? Prisma.sql`AND (lower(name), id) > (${cursor.n}, ${cursor.id}::uuid)`
    : Prisma.empty;

  const rows = await prisma.$queryRaw<SupplierListRow[]>`
    SELECT
      id,
      name,
      contact_info AS "contactInfo",
      address,
      version,
      created_at AS "createdAt",
      updated_at AS "updatedAt",
      lower(name) AS "sortName"
    FROM suppliers
    WHERE deleted_at IS NULL
      ${searchClause}
      ${cursorClause}
    ORDER BY lower(name) ASC, id ASC
    LIMIT ${query.limit + 1}
  `;

  const hasMore = rows.length > query.limit;
  const page = hasMore ? rows.slice(0, query.limit) : rows;
  const last = page.at(-1);
  return {
    items: page.map(({ sortName: _omit, ...rest }) => rest),
    nextCursor: hasMore && last ? encodeCursor({ n: last.sortName, id: last.id }) : null,
  };
}

export async function listSupplierOptions() {
  const items = await prisma.$queryRaw<{ id: string; name: string }[]>`
    SELECT id, name
    FROM suppliers
    WHERE deleted_at IS NULL
    ORDER BY lower(name) ASC, id ASC
    LIMIT ${MAX_SUPPLIER_OPTIONS}
  `;
  return { items };
}

export async function createSupplier(tx: Tx, input: CreateSupplierInput) {
  return tx.supplier.create({
    data: { name: input.name, contactInfo: input.contactInfo ?? null, address: input.address ?? null },
    select: supplierSelect,
  });
}

export interface SupplierImportSummary {
  totalRows: number;
  inserted: number;
  skippedExisting: number;
  skippedInFile: number;
}

/**
 * Duplicates (case-insensitive, whitespace-normalised name) are skipped, never updated: first occurrence in
 * the file wins, and names already active in the database are left untouched via ON CONFLICT DO NOTHING
 * against the partial unique index, which also makes concurrent imports/creates race-free.
 */
export async function importSuppliers(tx: Tx, rows: SupplierImportRow[]): Promise<SupplierImportSummary> {
  const unique = new Map<string, SupplierImportRow>();
  for (const row of rows) {
    const key = row.name.toLowerCase();
    if (!unique.has(key)) unique.set(key, row);
  }
  const candidates = [...unique.values()];

  let inserted = 0;
  for (let i = 0; i < candidates.length; i += IMPORT_CHUNK) {
    const batch = candidates.slice(i, i + IMPORT_CHUNK);
    const created = await tx.supplier.createMany({
      data: batch.map((r) => ({
        name: r.name,
        contactInfo: r.contactInfo ?? null,
        address: r.address ?? null,
      })),
      skipDuplicates: true,
    });
    inserted += created.count;
  }

  return {
    totalRows: rows.length,
    inserted,
    skippedExisting: candidates.length - inserted,
    skippedInFile: rows.length - candidates.length,
  };
}

async function lockSupplier(tx: Tx, id: string, expectedVersion: number): Promise<void> {
  const [row] = await tx.$queryRaw<{ version: number }[]>`
    SELECT version FROM suppliers WHERE id = ${id}::uuid AND deleted_at IS NULL FOR UPDATE NOWAIT
  `;
  if (!row) throw notFound('Supplier');
  if (row.version !== expectedVersion) {
    throw conflict('VERSION_CONFLICT', 'Supplier was modified by another request', { currentVersion: row.version });
  }
}

export async function updateSupplier(id: string, input: UpdateSupplierInput) {
  return withTx(async (tx) => {
    await lockSupplier(tx, id, input.version);
    return tx.supplier.update({
      where: { id },
      data: {
        ...(input.name !== undefined ? { name: input.name } : {}),
        ...(input.contactInfo !== undefined ? { contactInfo: input.contactInfo } : {}),
        ...(input.address !== undefined ? { address: input.address } : {}),
        version: { increment: 1 },
        updatedAt: new Date(),
      },
      select: supplierSelect,
    });
  });
}

/** Soft delete: purchase orders keep their FK and their supplier snapshot. */
export async function deleteSupplier(id: string, version: number): Promise<void> {
  await withTx(async (tx) => {
    await lockSupplier(tx, id, version);
    await tx.supplier.update({
      where: { id },
      data: { deletedAt: new Date(), version: { increment: 1 }, updatedAt: new Date() },
    });
  });
}
