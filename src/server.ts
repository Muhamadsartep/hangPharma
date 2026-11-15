import 'dotenv/config';
import { createApp } from './app.js';
import { env } from './config/env.js';
import { pool, prisma } from './db/client.js';
import { startMaintenanceWorker } from './workers/maintenance.js';
import { startBackupCron } from './modules/backups/backups.cron.js';

const server = createApp().listen(env.PORT, () => console.log(`API listening on :${env.PORT}`));
const stopMaintenanceWorker = startMaintenanceWorker();
const stopBackupCron = startBackupCron();

let shuttingDown = false;
const shutdown = (signal: string) => {
  if (shuttingDown) return;
  shuttingDown = true;
  console.log(`${signal} received, draining`);
  setTimeout(() => process.exit(1), 10_000).unref();
  server.close(() => {
    try {
      stopBackupCron();
    } catch {}
    void stopMaintenanceWorker()
      .then(() => prisma.$disconnect())
      .then(() => pool.end())
      .finally(() => process.exit(0));
  });
};

process.on('SIGTERM', () => shutdown('SIGTERM'));
process.on('SIGINT', () => shutdown('SIGINT'));
