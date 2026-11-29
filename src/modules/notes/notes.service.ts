import { Prisma, type UserRole } from '@prisma/client';
import { prisma } from '../../db/client.js';
import { forbidden, notFound } from '../../lib/errors.js';
import type { Actor } from '../../lib/http.js';
import type { CreateNoteInput, ListNotesQuery, UpdateNoteInput } from './notes.schemas.js';

const userSelect = {
  id: true,
  email: true,
  role: true,
} as const;

export async function listNotes(actor: Actor, query: ListNotesQuery) {
  const isAdmin = actor.role.toUpperCase() === 'ADMIN';

  // Fast, tokenized multi-word search + pg_trgm fuzzy matching
  if (query.q) {
    const trimmedQ = query.q.trim();
    const tokens = trimmedQ.split(/\s+/).filter(Boolean);
    const prefixPattern = `${trimmedQ}%`;

    const titleTokenClauses = tokens.map((t) => Prisma.sql`split_part(n.text, E'\n', 1) ILIKE ${`%${t}%`}`);
    const bodyTokenClauses = tokens.map((t) => Prisma.sql`n.text ILIKE ${`%${t}%`}`);

    const titleTokensAnd =
      titleTokenClauses.length > 0 ? Prisma.join(titleTokenClauses, ' AND ') : Prisma.sql`TRUE`;
    const bodyTokensAnd =
      bodyTokenClauses.length > 0 ? Prisma.join(bodyTokenClauses, ' AND ') : Prisma.sql`TRUE`;

    const andConditions: Prisma.Sql[] = [];

    if (isAdmin) {
      if (query.userId) {
        andConditions.push(Prisma.sql`n.user_id = ${query.userId}::uuid`);
      }
    } else {
      andConditions.push(Prisma.sql`n.user_id = ${actor.id}::uuid`);
    }

    if (query.isCompleted !== undefined) {
      andConditions.push(Prisma.sql`n.is_completed = ${query.isCompleted}`);
    }

    const extraFilterClause =
      andConditions.length > 0 ? Prisma.sql`AND ${Prisma.join(andConditions, ' AND ')}` : Prisma.empty;

    const rows = await prisma.$queryRaw<
      {
        id: string;
        text: string;
        isCompleted: boolean;
        userId: string;
        createdAt: Date;
        updatedAt: Date;
        user_id: string;
        user_email: string;
        user_role: UserRole;
      }[]
    >`
      WITH ranked AS (
        SELECT
          n.id,
          n.text,
          n.is_completed AS "isCompleted",
          n.user_id AS "userId",
          n.created_at AS "createdAt",
          n.updated_at AS "updatedAt",
          u.id AS "user_id",
          u.email AS "user_email",
          u.role AS "user_role",
          similarity(n.text, ${trimmedQ}) AS text_sim,
          similarity(split_part(n.text, E'\n', 1), ${trimmedQ}) AS title_sim,
          word_similarity(${trimmedQ}, n.text) AS word_sim,
          CASE
            -- Tier 1 (Highest): Title / text starts with q or exact match
            WHEN n.text ILIKE ${prefixPattern} OR lower(split_part(n.text, E'\n', 1)) = lower(${trimmedQ}) THEN 1

            -- Tier 2: Title (first line) contains all search tokens
            WHEN (${titleTokensAnd}) THEN 2

            -- Tier 3: Note content/body contains all search tokens (any order)
            WHEN (${bodyTokensAnd}) THEN 3

            -- Tier 4: Fuzzy match via pg_trgm (similarity / word_similarity)
            WHEN (similarity(n.text, ${trimmedQ}) > 0.25 OR word_similarity(${trimmedQ}, n.text) > 0.35) THEN 4

            ELSE 5
          END AS rank_tier
        FROM notes n
        JOIN users u ON u.id = n.user_id
        WHERE
          (
            n.text ILIKE ${prefixPattern}
            OR (${bodyTokensAnd})
            OR (similarity(n.text, ${trimmedQ}) > 0.25 OR word_similarity(${trimmedQ}, n.text) > 0.35)
          )
          ${extraFilterClause}
      )
      SELECT
        id,
        text,
        "isCompleted",
        "userId",
        "createdAt",
        "updatedAt",
        "user_id",
        "user_email",
        "user_role"
      FROM ranked
      ORDER BY
        rank_tier ASC,
        greatest(title_sim, word_sim) DESC,
        text_sim DESC,
        "isCompleted" ASC,
        "updatedAt" DESC,
        "createdAt" DESC,
        id DESC
      LIMIT 100
    `;

    return rows.map((r) => ({
      id: r.id,
      text: r.text,
      isCompleted: r.isCompleted,
      userId: r.userId,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
      user: {
        id: r.user_id,
        email: r.user_email,
        role: r.user_role,
      },
    }));
  }

  const where: {
    userId?: string;
    isCompleted?: boolean;
  } = {};

  if (isAdmin) {
    if (query.userId) {
      where.userId = query.userId;
    }
  } else {
    // Non-admins can only see their own notes
    where.userId = actor.id;
  }

  if (query.isCompleted !== undefined) {
    where.isCompleted = query.isCompleted;
  }

  return prisma.note.findMany({
    where,
    include: {
      user: {
        select: userSelect,
      },
    },
    orderBy: [{ isCompleted: 'asc' }, { createdAt: 'desc' }],
  });
}

export async function createNote(actor: Actor, input: CreateNoteInput) {
  return prisma.note.create({
    data: {
      text: input.text,
      userId: actor.id,
    },
    include: {
      user: {
        select: userSelect,
      },
    },
  });
}

export async function updateNote(actor: Actor, id: string, input: UpdateNoteInput) {
  const note = await prisma.note.findUnique({
    where: { id },
  });

  if (!note) {
    throw notFound('Note');
  }

  const isAdmin = actor.role.toUpperCase() === 'ADMIN';
  if (!isAdmin && note.userId !== actor.id) {
    throw forbidden();
  }

  return prisma.note.update({
    where: { id },
    data: {
      ...(input.text !== undefined ? { text: input.text } : {}),
      ...(input.isCompleted !== undefined ? { isCompleted: input.isCompleted } : {}),
    },
    include: {
      user: {
        select: userSelect,
      },
    },
  });
}

export async function deleteNote(actor: Actor, id: string) {
  const note = await prisma.note.findUnique({
    where: { id },
  });

  if (!note) {
    throw notFound('Note');
  }

  const isAdmin = actor.role.toUpperCase() === 'ADMIN';
  if (!isAdmin && note.userId !== actor.id) {
    throw forbidden();
  }

  await prisma.note.delete({
    where: { id },
  });
}

