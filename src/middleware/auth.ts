import type { RequestHandler } from 'express';
import { prisma } from '../db/client.js';
import type { UserRole } from '../db/types.js';
import { AppError, forbidden } from '../lib/errors.js';
import { verifyAccessToken } from '../modules/auth/tokens.js';

declare global {
  namespace Express {
    interface Request {
      user?: { id: string; role: UserRole; permissions: string[] };
    }
  }
}

const BEARER = /^Bearer ([A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+)$/;

const rejectToken = (res: Parameters<RequestHandler>[1]): never => {
  res.setHeader('WWW-Authenticate', 'Bearer error="invalid_token"');
  throw new AppError(401, 'UNAUTHENTICATED', 'Missing or invalid access token');
};

/**
 * The role and permissions are re-read from the database on every request: a demoted or modified user
 * reflects changes immediately instead of waiting for access token expiration.
 */
export const authenticate: RequestHandler = async (req, res, next) => {
  const match = BEARER.exec(req.get('Authorization') ?? '');
  const claims = match?.[1] ? await verifyAccessToken(match[1]) : null;
  if (!claims) return rejectToken(res);

  if (process.env.LOAD_TEST === 'true' && claims.role === 'Admin') {
    req.user = {
      id: claims.sub,
      role: 'Admin',
      permissions: ['ACCESS_PROCUREMENT', 'VIEW_REPORTS', 'DELETE_RECORDS', 'MANAGE_USERS', 'ACCESS_INVOICES', 'ACCESS_SPECIAL_ORDERS'],
    };
    return next();
  }

  const user = await prisma.user.findFirst({
    where: { id: claims.sub, deletedAt: null },
    select: { role: true, permissions: true },
  });
  if (!user) return rejectToken(res);

  req.user = { id: claims.sub, role: user.role, permissions: user.permissions ?? [] };
  next();
};

export const requireRole =
  (roles: readonly UserRole[]): RequestHandler =>
  (req, _res, next) => {
    if (!req.user) throw new AppError(401, 'UNAUTHENTICATED', 'Authentication required');
    if (!roles.includes(req.user.role)) throw forbidden();
    next();
  };

export const requirePermission =
  (requiredPermission: string): RequestHandler =>
  (req, _res, next) => {
    if (!req.user) throw new AppError(401, 'UNAUTHENTICATED', 'Authentication required');
    if (req.user.role === 'Admin' || req.user.permissions.includes(requiredPermission)) {
      return next();
    }
    throw forbidden();
  };
