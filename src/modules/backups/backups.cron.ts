import cron from 'node-cron';
import { createDatabaseBackup } from './backups.service.js';

/**
 * Initializes the automated database backup cron job.
 * Executes daily at 2:00 AM ('0 2 * * *').
 */
export function startBackupCron(): () => void {
  const task = cron.schedule('0 2 * * *', async () => {
    console.log('[BACKUP] Starting scheduled daily database backup at 2:00 AM...');
    try {
      const backup = await createDatabaseBackup();
      console.log(`[BACKUP] Scheduled backup completed: ${backup.filename} (${backup.size} bytes)`);
    } catch (err) {
      console.error('[BACKUP] Scheduled daily backup failed:', err);
    }
  });

  return () => {
    task.stop();
  };
}
