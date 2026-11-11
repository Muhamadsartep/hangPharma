import type { Prisma } from '@prisma/client';
import { prisma, withTx, type Tx } from '../../db/client.js';
import type { UserRole } from '../../db/types.js';
import { conflict, notFound, unprocessable } from '../../lib/errors.js';
import type { Actor } from '../../lib/http.js';
import { decodeCursor, keysetBeforeWhere, paginate } from '../../lib/pagination.js';
import type { ListUsersQuery, UpdateUserInput } from './users.schemas.js';

const userSelect = {
  id: true,
  email: true,
  role: true,
  permissions: true,
  version: true,
  createdAt: true,
  updatedAt: true,
} satisfies Prisma.UserSelect;

const revokeAllSessions = (tx: Tx, userId: string) =>
  tx.refreshToken.updateMany({
    where: { userId, revokedAt: null },
    data: { revokedAt: new Date(), revokedReason: 'admin_change' },
  });

interface LockedUserRow {
  id: string;
  role: UserRole;
  email: string;
  version: number;
}

/**
 * Locks every active Admin (fixed id order) BEFORE the target row, so concurrent demotions/deletions
 * serialise and can never leave the system without an Admin.
 */
async function lockAdminsAndTarget(tx: Tx, id: string, expectedVersion: number) {
  const admins = await tx.$queryRaw<{ id: string }[]>`
    SELECT id FROM users WHERE role = 'Admin' AND deleted_at IS NULL ORDER BY id ASC FOR UPDATE
  `;

  const [target] = await tx.$queryRaw<LockedUserRow[]>`
    SELECT id, role, email, version FROM users WHERE id = ${id}::uuid AND deleted_at IS NULL FOR UPDATE
  `;

  if (!target) throw notFound('User');
  if (target.version !== expectedVersion) {
    throw conflict('VERSION_CONFLICT', 'User was modified by another request', { currentVersion: target.version });
  }
  return { target, adminCount: admins.length };
}

function assertAdminRemains(target: { role: UserRole }, nextRole: UserRole | null, adminCount: number): void {
  if (target.role === 'Admin' && nextRole !== 'Admin' && adminCount <= 1) {
    throw conflict('LAST_ADMIN', 'At least one active Admin must remain');
  }
}

export async function listUsers(query: ListUsersQuery) {
  const cursor = decodeCursor(query.cursor);
  const andFilters: Prisma.UserWhereInput[] = [{ deletedAt: null }];
  if (query.q) andFilters.push({ email: { contains: query.q, mode: 'insensitive' } });
  if (query.role) andFilters.push({ role: query.role });
  if (cursor) andFilters.push(keysetBeforeWhere(cursor));

  const rows = await prisma.user.findMany({
    where: { AND: andFilters },
    select: userSelect,
    orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
    take: query.limit + 1,
  });

  return paginate(rows, query.limit);
}

export async function getUser(id: string) {
  const row = await prisma.user.findFirst({
    where: { id, deletedAt: null },
    select: userSelect,
  });
  if (!row) throw notFound('User');
  return row;
}

/** `passwordHash` is computed by the caller outside the transaction; Argon2 must not hold a DB connection. */
export async function createUser(
  tx: Tx,
  input: { email: string; role: UserRole; passwordHash: string; permissions?: string[] },
) {
  return tx.user.create({
    data: {
      email: input.email,
      role: input.role,
      passwordHash: input.passwordHash,
      permissions: input.permissions ?? [],
    },
    select: userSelect,
  });
}

export async function updateUser(
  actor: Actor,
  id: string,
  input: Omit<UpdateUserInput, 'password'>,
  passwordHash: string | null,
) {
  return withTx(async (tx) => {
    const { target, adminCount } = await lockAdminsAndTarget(tx, id, input.version);

    if (input.role !== undefined && input.role !== target.role) {
      if (target.id === actor.id) throw unprocessable('SELF_ROLE_CHANGE', 'You cannot change your own role');
      assertAdminRemains(target, input.role, adminCount);
    }

    const row = await tx.user.update({
      where: { id },
      data: {
        ...(input.email !== undefined ? { email: input.email } : {}),
        ...(input.role !== undefined ? { role: input.role } : {}),
        ...(input.permissions !== undefined ? { permissions: input.permissions } : {}),
        ...(passwordHash !== null ? { passwordHash } : {}),
        version: { increment: 1 },
        updatedAt: new Date(),
      },
      select: userSelect,
    });

    const credentialsChanged =
      passwordHash !== null ||
      (input.role !== undefined && input.role !== target.role) ||
      input.permissions !== undefined ||
      (input.email !== undefined && input.email !== target.email);
    if (credentialsChanged && target.id !== actor.id) await revokeAllSessions(tx, id);

    return row;
  });
}

/** Soft delete: orders, invoices and requests keep their FK to the user for audit. */
export async function deleteUser(actor: Actor, id: string, version: number): Promise<void> {
  if (id === actor.id) throw unprocessable('SELF_DELETE', 'You cannot deactivate your own account');

  await withTx(async (tx) => {
    const { target, adminCount } = await lockAdminsAndTarget(tx, id, version);
    assertAdminRemains(target, null, adminCount);

    await tx.user.update({
      where: { id },
      data: { deletedAt: new Date(), version: { increment: 1 }, updatedAt: new Date() },
    });
    await revokeAllSessions(tx, id);
  });
}
