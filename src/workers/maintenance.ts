import { Prisma } from '@prisma/client';
import { withTx } from '../db/client.js';

const ADVISORY_LOCK_KEY = 0x1de9_7001;
const BATCH_SIZE = 5_000;
const MAX_BATCHES_PER_TASK = 200;

interface PurgeTask {
  name: string;
  deleteBatch: Prisma.Sql;
}

const tasks: PurgeTask[] = [
  {
    name: 'idempotency_keys',
    deleteBatch: Prisma.sql`
      DELETE FROM idempotency_keys
      WHERE ctid = ANY (ARRAY(
        SELECT ctid FROM idempotency_keys
        WHERE created_at < now() - interval '24 hours'
        LIMIT ${BATCH_SIZE}
        FOR UPDATE SKIP LOCKED
      ))`,
  },
  {
    // Kept 1 day past expiry so reuse detection still sees recently rotated tokens.
    name: 'refresh_tokens',
    deleteBatch: Prisma.sql`
      DELETE FROM refresh_tokens
      WHERE ctid = ANY (ARRAY(
        SELECT ctid FROM refresh_tokens
        WHERE expires_at < now() - interval '1 day'
        LIMIT ${BATCH_SIZE}
        FOR UPDATE SKIP LOCKED
      ))`,
  },
];

/** Returns null when another instance holds the cluster-wide lock (transaction-scoped, pool-safe). */
async function runBatch(statement: Prisma.Sql): Promise<number | null> {
  return withTx(async (tx) => {
    const [lock] = await tx.$queryRaw<{ acquired: boolean }[]>`
      SELECT pg_try_advisory_xact_lock(${ADVISORY_LOCK_KEY}) AS acquired
    `;
    if (lock?.acquired !== true) return null;
    return tx.$executeRaw(statement);
  });
}

export async function runMaintenance(): Promise<Record<string, number>> {
  const purged: Record<string, number> = {};
  for (const task of tasks) {
    let total = 0;
    for (let i = 0; i < MAX_BATCHES_PER_TASK; i++) {
      const deleted = await runBatch(task.deleteBatch);
      if (deleted === null) return purged;
      total += deleted;
      if (deleted < BATCH_SIZE) break;
    }
    purged[task.name] = total;
  }
  return purged;
}

export function startMaintenanceWorker({
  intervalMs = 15 * 60_000,
  jitterMs = 60_000,
}: { intervalMs?: number; jitterMs?: number } = {}): () => Promise<void> {
  let timer: NodeJS.Timeout | null = null;
  let running: Promise<void> | null = null;
  let stopped = false;

  const schedule = (delay: number) => {
    if (stopped) return;
    timer = setTimeout(tick, delay);
    timer.unref();
  };

  const tick = () => {
    running = runMaintenance()
      .then((purged) => {
        const nonZero = Object.entries(purged).filter(([, n]) => n > 0);
        if (nonZero.length > 0) console.info('[maintenance] purged', Object.fromEntries(nonZero));
      })
      .catch((err: unknown) => console.error('[maintenance] run failed', err))
      .finally(() => {
        running = null;
        schedule(intervalMs + Math.floor(Math.random() * jitterMs));
      });
  };

  schedule(Math.floor(Math.random() * jitterMs));

  return async () => {
    stopped = true;
    if (timer) clearTimeout(timer);
    if (running) await running;
  };
}
