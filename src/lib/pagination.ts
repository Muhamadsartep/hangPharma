import { z } from 'zod';
import { badRequest } from './errors.js';

const cursorPayloadSchema = z.object({
  t: z.string().regex(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3,6}Z$/),
  id: z.uuid(),
});

export type Cursor = z.infer<typeof cursorPayloadSchema>;

export const paginationQuerySchema = z.object({
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(100).default(10),
  cursor: z.string().max(256).optional(),
});

export function decodeCursor(raw: string | undefined): Cursor | null {
  if (!raw) return null;
  try {
    const json: unknown = JSON.parse(Buffer.from(raw, 'base64url').toString('utf8'));
    return cursorPayloadSchema.parse(json);
  } catch {
    throw badRequest('INVALID_CURSOR', 'Malformed pagination cursor');
  }
}

export const encodeCursor = (c: Cursor): string => Buffer.from(JSON.stringify(c), 'utf8').toString('base64url');

/**
 * Prisma filter for `ORDER BY created_at DESC, id DESC`:
 * `(created_at < t) OR (created_at = t AND id < c.id)`.
 */
export function keysetBeforeWhere(c: Cursor): {
  OR: [{ createdAt: { lt: Date } }, { createdAt: Date; id: { lt: string } }];
} {
  const ts = new Date(c.t);
  return {
    OR: [{ createdAt: { lt: ts } }, { createdAt: ts, id: { lt: c.id } }],
  };
}

export function paginate<T extends { createdAt: Date; id: string }>(
  rows: T[],
  limit: number,
): { items: T[]; nextCursor: string | null } {
  const hasMore = rows.length > limit;
  const items = hasMore ? rows.slice(0, limit) : rows;
  const last = items.at(-1);
  return {
    items,
    nextCursor: hasMore && last ? encodeCursor({ t: last.createdAt.toISOString(), id: last.id }) : null,
  };
}

export interface PaginationMeta {
  total: number;
  page: number;
  limit: number;
  totalPages: number;
}

export interface PaginatedResponse<T> {
  data: T[];
  meta: PaginationMeta;
  // Backwards compatibility fields
  items: T[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
  nextCursor: string | null;
}

export function toPaginatedResponse<T extends { createdAt?: Date | string; id?: string }>(
  data: T[],
  total: number,
  page: number,
  limit: number,
): PaginatedResponse<T> {
  const totalPages = Math.max(1, Math.ceil(total / limit));
  const hasMore = page < totalPages;
  const last = data.at(-1);
  const nextCursor =
    hasMore && last && last.createdAt && last.id
      ? encodeCursor({
          t: typeof last.createdAt === 'string' ? last.createdAt : last.createdAt.toISOString(),
          id: last.id,
        })
      : null;

  return {
    data,
    meta: {
      total,
      page,
      limit,
      totalPages,
    },
    items: data,
    total,
    page,
    limit,
    totalPages,
    nextCursor,
  };
}

