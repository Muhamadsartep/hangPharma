import { Router, type RequestHandler, type Response } from 'express';
import { ipKeyGenerator, rateLimit } from 'express-rate-limit';
import { env } from '../../config/env.js';
import { AppError } from '../../lib/errors.js';
import { login, logout, rotateRefreshToken, type AuthResult } from './auth.service.js';
import { loginSchema } from './auth.schemas.js';
import { clearRefreshCookie, readRefreshCookie, setRefreshCookie } from './cookies.js';

export const authRouter = Router();

/**
 * Defense in depth on top of SameSite=Strict: cookie-authenticated endpoints only accept
 * requests whose Origin is exactly the PWA origin (or localhost in development). Browsers always send Origin on POST.
 */
const requireAppOrigin: RequestHandler = (req, _res, next) => {
  const origin = req.get('Origin');
  if (!origin) return next();
  if (origin === env.APP_ORIGIN) return next();
  if (env.NODE_ENV !== 'production' && /^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin)) {
    return next();
  }
  throw new AppError(403, 'ORIGIN_REJECTED', 'Cross-origin request rejected');
};

const noStore: RequestHandler = (_req, res, next) => {
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('Pragma', 'no-cache');
  next();
};

/**
 * In-memory store is per-instance. Behind a load balancer with N instances the effective limit is N×;
 * swap in a shared store (e.g. rate-limit-redis) before horizontal scaling.
 */
const loginLimiter = rateLimit({
  windowMs: 15 * 60_000,
  limit: 10,
  standardHeaders: 'draft-8',
  legacyHeaders: false,
  keyGenerator: (req) => {
    const email: unknown = (req.body as Record<string, unknown> | undefined)?.email;
    return `${ipKeyGenerator(req.ip ?? '0.0.0.0')}|${typeof email === 'string' ? email.toLowerCase().slice(0, 254) : ''}`;
  },
  handler: () => {
    throw new AppError(429, 'TOO_MANY_ATTEMPTS', 'Too many sign-in attempts; try again later');
  },
});

const refreshLimiter = rateLimit({
  windowMs: 60_000,
  limit: 30,
  standardHeaders: 'draft-8',
  legacyHeaders: false,
  handler: () => {
    throw new AppError(429, 'TOO_MANY_REQUESTS', 'Too many refresh attempts');
  },
});

function sendSession(res: Response, result: AuthResult): void {
  if (result.refresh) setRefreshCookie(res, result.refresh.raw, result.refresh.expiresAt);
  res.json({ accessToken: result.accessToken, expiresIn: result.expiresIn, user: result.user });
}

authRouter.use(noStore, requireAppOrigin);

authRouter.post('/login', loginLimiter, async (req, res) => {
  const input = loginSchema.parse(req.body);
  sendSession(res, await login(input, req.get('User-Agent') ?? null));
});

authRouter.post('/refresh', refreshLimiter, async (req, res) => {
  const raw = readRefreshCookie(req);
  if (!raw) {
    clearRefreshCookie(res);
    throw new AppError(401, 'INVALID_SESSION', 'No session');
  }
  try {
    sendSession(res, await rotateRefreshToken(raw, req.get('User-Agent') ?? null));
  } catch (err) {
    if (err instanceof AppError && err.status === 401) clearRefreshCookie(res);
    throw err;
  }
});

authRouter.post('/logout', async (req, res) => {
  const raw = readRefreshCookie(req);
  if (raw) await logout(raw);
  clearRefreshCookie(res);
  res.status(204).end();
});
