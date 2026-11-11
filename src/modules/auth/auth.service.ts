import { randomUUID } from 'node:crypto';
import { env } from '../../config/env.js';
import { prisma, withTx, type Tx } from '../../db/client.js';
import type { UserRole } from '../../db/types.js';
import { AppError } from '../../lib/errors.js';
import type { LoginInput } from './auth.schemas.js';
import { verifyPassword } from './password.js';
import { generateRefreshToken, hashRefreshToken, signAccessToken } from './tokens.js';

const DAY_MS = 86_400_000;
/** Window in which a just-rotated token is accepted again: covers parallel tabs/SW refreshing at once. */
const ROTATION_GRACE_MS = 15_000;

export interface SessionUser {
  id: string;
  email: string;
  role: UserRole;
  permissions: string[];
}

export interface IssuedRefreshToken {
  raw: string;
  expiresAt: Date;
}

export interface AuthResult {
  accessToken: string;
  expiresIn: number;
  user: SessionUser;
  /** null => keep the cookie the browser already holds (grace-window replay). */
  refresh: IssuedRefreshToken | null;
}

const invalidSession = () => new AppError(401, 'INVALID_SESSION', 'Session expired or revoked; sign in again');

async function issueRefreshToken(
  tx: Tx,
  userId: string,
  familyId: string,
  sessionExpiresAt: Date,
  userAgent: string | null,
): Promise<IssuedRefreshToken & { id: string }> {
  const raw = generateRefreshToken();
  const expiresAt = new Date(Math.min(Date.now() + env.REFRESH_TOKEN_IDLE_DAYS * DAY_MS, sessionExpiresAt.getTime()));
  const row = await tx.refreshToken.create({
    data: {
      userId,
      familyId,
      tokenHash: hashRefreshToken(raw),
      expiresAt,
      sessionExpiresAt,
      userAgent: userAgent?.slice(0, 512) ?? null,
    },
    select: { id: true },
  });
  return { id: row.id, raw, expiresAt };
}

const revokeFamily = (tx: Tx, familyId: string, reason: 'reuse' | 'logout' | 'user_gone') =>
  tx.refreshToken.updateMany({
    where: { familyId, revokedAt: null },
    data: { revokedAt: new Date(), revokedReason: reason },
  });

export async function login(input: LoginInput, userAgent: string | null): Promise<AuthResult> {
  const user = await prisma.user.findFirst({
    where: { email: { equals: input.email, mode: 'insensitive' }, deletedAt: null },
    select: { id: true, email: true, role: true, permissions: true, passwordHash: true },
  });

  const valid = await verifyPassword(user?.passwordHash ?? null, input.password);
  if (!user || !valid) throw new AppError(401, 'INVALID_CREDENTIALS', 'Invalid email or password');

  const sessionExpiresAt = new Date(Date.now() + env.REFRESH_SESSION_MAX_DAYS * DAY_MS);
  const refresh = await withTx((tx) => issueRefreshToken(tx, user.id, randomUUID(), sessionExpiresAt, userAgent));
  const access = await signAccessToken({ sub: user.id, role: user.role });

  return {
    accessToken: access.token,
    expiresIn: access.expiresIn,
    user: { id: user.id, email: user.email, role: user.role, permissions: user.permissions ?? [] },
    refresh: { raw: refresh.raw, expiresAt: refresh.expiresAt },
  };
}

type RotationOutcome =
  | { kind: 'rotated'; user: SessionUser; refresh: IssuedRefreshToken | null }
  | { kind: 'rejected' };

interface LockedRefreshTokenRow {
  id: string;
  familyId: string;
  expiresAt: Date;
  sessionExpiresAt: Date;
  revokedAt: Date | null;
  revokedReason: string | null;
  userId: string;
  email: string;
  role: UserRole;
  permissions: string[];
  userDeletedAt: Date | null;
}

/**
 * Single-use rotation under a row lock. Reuse of a rotated token (outside grace) revokes the whole family
 * and COMMITS that revocation before rejecting, so an attacker holding a stolen token is locked out too.
 */
export async function rotateRefreshToken(raw: string, userAgent: string | null): Promise<AuthResult> {
  const tokenHash = hashRefreshToken(raw);
  const outcome = await withTx(async (tx): Promise<RotationOutcome> => {
    const [row] = await tx.$queryRaw<LockedRefreshTokenRow[]>`
      SELECT
        rt.id,
        rt.family_id AS "familyId",
        rt.expires_at AS "expiresAt",
        rt.session_expires_at AS "sessionExpiresAt",
        rt.revoked_at AS "revokedAt",
        rt.revoked_reason AS "revokedReason",
        u.id AS "userId",
        u.email,
        u.role,
        u.permissions,
        u.deleted_at AS "userDeletedAt"
      FROM refresh_tokens rt
      INNER JOIN users u ON u.id = rt.user_id
      WHERE rt.token_hash = ${tokenHash}
      FOR UPDATE OF rt
    `;

    if (!row) return { kind: 'rejected' };
    const user: SessionUser = { id: row.userId, email: row.email, role: row.role, permissions: row.permissions ?? [] };

    if (row.revokedAt) {
      const withinGrace =
        row.revokedReason === 'rotated' && Date.now() - row.revokedAt.getTime() <= ROTATION_GRACE_MS;
      if (withinGrace && !row.userDeletedAt) return { kind: 'rotated', user, refresh: null };
      if (row.revokedReason === 'rotated') await revokeFamily(tx, row.familyId, 'reuse');
      return { kind: 'rejected' };
    }

    if (row.userDeletedAt) {
      await revokeFamily(tx, row.familyId, 'user_gone');
      return { kind: 'rejected' };
    }
    if (row.expiresAt.getTime() <= Date.now()) return { kind: 'rejected' };

    const next = await issueRefreshToken(tx, row.userId, row.familyId, row.sessionExpiresAt, userAgent);
    await tx.refreshToken.update({
      where: { id: row.id },
      data: { revokedAt: new Date(), revokedReason: 'rotated', replacedById: next.id },
    });

    return { kind: 'rotated', user, refresh: { raw: next.raw, expiresAt: next.expiresAt } };
  });

  if (outcome.kind === 'rejected') throw invalidSession();

  const access = await signAccessToken({ sub: outcome.user.id, role: outcome.user.role });
  return { accessToken: access.token, expiresIn: access.expiresIn, user: outcome.user, refresh: outcome.refresh };
}

export async function logout(raw: string): Promise<void> {
  const tokenHash = hashRefreshToken(raw);
  await withTx(async (tx) => {
    const row = await tx.refreshToken.findUnique({
      where: { tokenHash },
      select: { familyId: true },
    });
    if (row) await revokeFamily(tx, row.familyId, 'logout');
  });
}
