import { Prisma } from '@prisma/client';
import { prisma } from '../../db/client.js';
import type { SpecialOrderStatus } from '../../db/types.js';
import { notFound } from '../../lib/errors.js';
import type { Actor } from '../../lib/http.js';
import type {
  CreateSpecialOrderInput,
  ListSpecialOrdersQuery,
  UpdateSpecialOrderInput,
  UpdateSpecialOrderStatusInput,
} from './special-orders.schemas.js';

const specialOrderSelect = {
  id: true,
  itemName: true,
  notes: true,
  status: true,
  createdBy: true,
  createdAt: true,
  updatedAt: true,
  creator: {
    select: {
      id: true,
      email: true,
      role: true,
    },
  },
} satisfies Prisma.SpecialOrderSelect;

type RawSpecialOrderRow = Prisma.SpecialOrderGetPayload<{ select: typeof specialOrderSelect }>;

const serializeSpecialOrder = (row: RawSpecialOrderRow) => ({
  id: row.id,
  itemName: row.itemName,
  notes: row.notes,
  status: row.status,
  createdBy: row.creator
    ? {
        id: row.creator.id,
        email: row.creator.email,
        role: row.creator.role,
      }
    : null,
  createdAt: row.createdAt.toISOString(),
  updatedAt: row.updatedAt.toISOString(),
});

export async function listSpecialOrders(query: ListSpecialOrdersQuery) {
  if (query.q) {
    const trimmedQ = query.q.trim();
    const tokens = trimmedQ.split(/\s+/).filter(Boolean);
    const prefixPattern = `${trimmedQ}%`;

    const itemTokenClauses = tokens.map((t) => Prisma.sql`so.item_name ILIKE ${`%${t}%`}`);
    const notesTokenClauses = tokens.map((t) => Prisma.sql`so.notes ILIKE ${`%${t}%`}`);
    const combinedTokenClauses = tokens.map(
      (t) => Prisma.sql`(so.item_name || ' ' || coalesce(so.notes, '')) ILIKE ${`%${t}%`}`,
    );

    const itemTokensAnd =
      itemTokenClauses.length > 0 ? Prisma.join(itemTokenClauses, ' AND ') : Prisma.sql`TRUE`;
    const notesTokensAnd =
      notesTokenClauses.length > 0 ? Prisma.join(notesTokenClauses, ' AND ') : Prisma.sql`TRUE`;
    const combinedTokensAnd =
      combinedTokenClauses.length > 0 ? Prisma.join(combinedTokenClauses, ' AND ') : Prisma.sql`TRUE`;

    const statusClause = query.status
      ? Prisma.sql`AND so.status::text = ${query.status}`
      : Prisma.empty;

    const rows = await prisma.$queryRaw<
      {
        id: string;
        itemName: string;
        notes: string | null;
        status: SpecialOrderStatus;
        createdAt: Date;
        updatedAt: Date;
        creator_id: string | null;
        creator_email: string | null;
        creator_role: string | null;
      }[]
    >`
      WITH ranked AS (
        SELECT
          so.id,
          so.item_name AS "itemName",
          so.notes,
          so.status::text AS status,
          so.created_at AS "createdAt",
          so.updated_at AS "updatedAt",
          u.id AS "creator_id",
          u.email AS "creator_email",
          u.role::text AS "creator_role",
          similarity(so.item_name, ${trimmedQ}) AS item_sim,
          similarity(coalesce(so.notes, ''), ${trimmedQ}) AS notes_sim,
          word_similarity(${trimmedQ}, so.item_name) AS item_word_sim,
          CASE
            -- Tier 1 (Highest): item_name starts with q or exact match
            WHEN so.item_name ILIKE ${prefixPattern} OR lower(so.item_name) = lower(${trimmedQ}) THEN 1

            -- Tier 2: item_name contains all search tokens (any order)
            WHEN (${itemTokensAnd}) THEN 2

            -- Tier 3: item_name fuzzy match via pg_trgm
            WHEN (similarity(so.item_name, ${trimmedQ}) > 0.25 OR word_similarity(${trimmedQ}, so.item_name) > 0.35) THEN 3

            -- Tier 4 (Fallback): notes contain all tokens, fuzzy match on notes, or combined match
            WHEN (${notesTokensAnd}) THEN 4
            WHEN so.notes IS NOT NULL AND (similarity(so.notes, ${trimmedQ}) > 0.25 OR word_similarity(${trimmedQ}, so.notes) > 0.35) THEN 4.5
            WHEN (${combinedTokensAnd}) THEN 5

            ELSE 6
          END AS rank_tier
        FROM special_orders so
        LEFT JOIN users u ON u.id = so.created_by
        WHERE (
          so.item_name ILIKE ${prefixPattern}
          OR (${itemTokensAnd})
          OR (similarity(so.item_name, ${trimmedQ}) > 0.25 OR word_similarity(${trimmedQ}, so.item_name) > 0.35)
          OR (${notesTokensAnd})
          OR (so.notes IS NOT NULL AND (similarity(so.notes, ${trimmedQ}) > 0.25 OR word_similarity(${trimmedQ}, so.notes) > 0.35))
          OR (${combinedTokensAnd})
        )
        ${statusClause}
      )
      SELECT
        id,
        "itemName",
        notes,
        status,
        "createdAt",
        "updatedAt",
        "creator_id",
        "creator_email",
        "creator_role"
      FROM ranked
      ORDER BY
        rank_tier ASC,
        greatest(item_sim, item_word_sim) DESC,
        item_sim DESC,
        notes_sim DESC,
        "updatedAt" DESC,
        id DESC
    `;

    return rows.map((r) => ({
      id: r.id,
      itemName: r.itemName,
      notes: r.notes,
      status: r.status,
      createdBy:
        r.creator_id && r.creator_email && r.creator_role
          ? {
              id: r.creator_id,
              email: r.creator_email,
              role: r.creator_role,
            }
          : null,
      createdAt: r.createdAt.toISOString(),
      updatedAt: r.updatedAt.toISOString(),
    }));
  }

  const where: Prisma.SpecialOrderWhereInput = {};

  if (query.status) {
    where.status = query.status;
  }

  const rows = await prisma.specialOrder.findMany({
    where,
    select: specialOrderSelect,
    orderBy: [{ updatedAt: 'desc' }, { id: 'desc' }],
  });

  return rows.map(serializeSpecialOrder);
}

export async function getSpecialOrder(id: string) {
  const row = await prisma.specialOrder.findUnique({
    where: { id },
    select: specialOrderSelect,
  });

  if (!row) throw notFound('Special order');
  return serializeSpecialOrder(row);
}

export async function createSpecialOrder(actor: Actor, input: CreateSpecialOrderInput) {
  const row = await prisma.specialOrder.create({
    data: {
      itemName: input.itemName,
      notes: input.notes ?? null,
      status: input.status,
      createdBy: actor.id,
    },
    select: specialOrderSelect,
  });

  return serializeSpecialOrder(row);
}

export async function updateSpecialOrder(id: string, input: UpdateSpecialOrderInput) {
  const existing = await prisma.specialOrder.findUnique({ where: { id } });
  if (!existing) throw notFound('Special order');

  const row = await prisma.specialOrder.update({
    where: { id },
    data: {
      ...(input.itemName !== undefined ? { itemName: input.itemName } : {}),
      ...(input.notes !== undefined ? { notes: input.notes } : {}),
      ...(input.status !== undefined ? { status: input.status } : {}),
      updatedAt: new Date(),
    },
    select: specialOrderSelect,
  });

  return serializeSpecialOrder(row);
}

export async function updateSpecialOrderStatus(id: string, input: UpdateSpecialOrderStatusInput) {
  const existing = await prisma.specialOrder.findUnique({ where: { id } });
  if (!existing) throw notFound('Special order');

  const row = await prisma.specialOrder.update({
    where: { id },
    data: {
      status: input.status,
      updatedAt: new Date(),
    },
    select: specialOrderSelect,
  });

  return serializeSpecialOrder(row);
}

export async function deleteSpecialOrder(id: string) {
  const existing = await prisma.specialOrder.findUnique({ where: { id } });
  if (!existing) throw notFound('Special order');

  await prisma.specialOrder.delete({
    where: { id },
  });

  return { success: true };
}
