import { z } from 'zod';

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
  PORT: z.coerce.number().int().positive().default(3005),
  DATABASE_URL: z.url(),
  DB_POOL_MAX: z.coerce.number().int().positive().default(20),
  /** HS256 key; generate with: node -e "console.log(require('crypto').randomBytes(48).toString('base64url'))" */
  JWT_ACCESS_SECRET: z.string().min(48, 'JWT_ACCESS_SECRET must be at least 48 characters'),
  ACCESS_TOKEN_TTL_SECONDS: z.coerce.number().int().min(60).max(3600).default(900),
  REFRESH_TOKEN_IDLE_DAYS: z.coerce.number().int().min(1).max(30).default(7),
  REFRESH_SESSION_MAX_DAYS: z.coerce.number().int().min(1).max(90).default(30),
  /** Exact browser origin of the PWA, e.g. https://app.hangpharma.iq */
  APP_ORIGIN: z.url().transform((u) => new URL(u).origin),
  TRUST_PROXY_HOPS: z.coerce.number().int().min(0).default(1),
  /** Custom filesystem directory for database backups; falls back to ./backups */
  BACKUP_DIR_PATH: z.string().trim().optional(),
});

const parsed = envSchema.safeParse(process.env);
if (!parsed.success) {
  console.error('Invalid environment configuration:', z.flattenError(parsed.error).fieldErrors);
  process.exit(1);
}

export const env = parsed.data;
