import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { env } from '../../config/env.js';
import { pool } from '../../db/client.js';
import { notFound, unprocessable } from '../../lib/errors.js';

/**
 * Returns the resolved directory for database backup storage.
 * Reads from BACKUP_DIR_PATH environment variable if configured, otherwise defaults to ./backups.
 * Ensures the target directory is dynamically created if it doesn't already exist.
 */
export function getBackupsDir(): string {
  const customPath = env.BACKUP_DIR_PATH?.trim();
  const dir = customPath && customPath.length > 0
    ? path.resolve(customPath)
    : path.resolve(process.cwd(), 'backups');

  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
  }

  return dir;
}

export const BACKUPS_DIR = getBackupsDir();

export interface BackupFileInfo {
  filename: string;
  size: number;
  createdAt: string;
}

/**
 * Resolves the pg_dump command path across different environments (Linux, macOS, Windows).
 */
function getPgDumpCommand(): string {
  if (process.env.PG_DUMP_PATH && fs.existsSync(process.env.PG_DUMP_PATH)) {
    return process.env.PG_DUMP_PATH;
  }

  if (process.platform === 'win32') {
    const candidatePaths = [
      'C:\\Program Files\\PostgreSQL\\17\\bin\\pg_dump.exe',
      'C:\\Program Files\\PostgreSQL\\16\\bin\\pg_dump.exe',
      'C:\\Program Files\\PostgreSQL\\15\\bin\\pg_dump.exe',
      'C:\\Program Files\\PostgreSQL\\14\\bin\\pg_dump.exe',
    ];
    for (const p of candidatePaths) {
      if (fs.existsSync(p)) return p;
    }
  }

  return 'pg_dump';
}

/**
 * Resolves the psql command path across different environments (Linux, macOS, Windows).
 */
function getPsqlCommand(): string {
  if (process.env.PSQL_PATH && fs.existsSync(process.env.PSQL_PATH)) {
    return process.env.PSQL_PATH;
  }

  if (process.platform === 'win32') {
    const candidatePaths = [
      'C:\\Program Files\\PostgreSQL\\17\\bin\\psql.exe',
      'C:\\Program Files\\PostgreSQL\\16\\bin\\psql.exe',
      'C:\\Program Files\\PostgreSQL\\15\\bin\\psql.exe',
      'C:\\Program Files\\PostgreSQL\\14\\bin\\psql.exe',
    ];
    for (const p of candidatePaths) {
      if (fs.existsSync(p)) return p;
    }
  }

  return 'psql';
}

/**
 * Formats a Date object into backup-YYYY-MM-DD-HH-mm.sql
 */
export function generateBackupFilename(date = new Date()): string {
  const pad = (n: number) => String(n).padStart(2, '0');
  const year = date.getFullYear();
  const month = pad(date.getMonth() + 1);
  const day = pad(date.getDate());
  const hours = pad(date.getHours());
  const minutes = pad(date.getMinutes());
  const seconds = pad(date.getSeconds());

  const dir = getBackupsDir();
  const base = `backup-${year}-${month}-${day}-${hours}-${minutes}`;
  const filePath = path.join(dir, `${base}.sql`);

  // If a backup was already created within this exact minute, append seconds to guarantee unique filename
  return fs.existsSync(filePath) ? `${base}-${seconds}.sql` : `${base}.sql`;
}

/**
 * Triggers a PostgreSQL database backup using child_process.spawn with pg_dump.
 */
export async function createDatabaseBackup(): Promise<BackupFileInfo> {
  const dir = getBackupsDir();
  const filename = generateBackupFilename();
  const filePath = path.join(dir, filename);

  const parsedUrl = new URL(env.DATABASE_URL);
  const pgDumpCmd = getPgDumpCommand();

  const pgEnv: NodeJS.ProcessEnv = {
    ...process.env,
    PGPASSWORD: decodeURIComponent(parsedUrl.password || ''),
  };

  const args = [
    '--dbname',
    env.DATABASE_URL,
    '--no-owner',
    '--no-privileges',
    '--clean',
    '--if-exists',
    '-f',
    filePath,
  ];

  return new Promise((resolve, reject) => {
    const child = spawn(pgDumpCmd, args, { env: pgEnv });

    let stderr = '';
    child.stderr.on('data', (chunk) => {
      stderr += chunk.toString();
    });

    child.on('error', (err) => {
      if (fs.existsSync(filePath)) {
        try {
          fs.unlinkSync(filePath);
        } catch {}
      }
      reject(new Error(`Failed to spawn pg_dump (${pgDumpCmd}): ${err.message}`));
    });

    child.on('close', (code) => {
      if (code !== 0) {
        if (fs.existsSync(filePath)) {
          try {
            fs.unlinkSync(filePath);
          } catch {}
        }
        reject(new Error(`pg_dump failed with exit code ${code}: ${stderr || 'Unknown error'}`));
        return;
      }

      try {
        const stats = fs.statSync(filePath);
        resolve({
          filename,
          size: stats.size,
          createdAt: stats.birthtime.toISOString() || stats.mtime.toISOString(),
        });
      } catch (statErr) {
        reject(statErr);
      }
    });
  });
}

/**
 * Lists all backup files in the backups/ directory, sorted newest first.
 */
export function listBackups(): BackupFileInfo[] {
  const dir = getBackupsDir();

  const files = fs.readdirSync(dir);
  const backups = files
    .filter((f) => f.startsWith('backup-') && f.endsWith('.sql'))
    .map((filename) => {
      try {
        const filePath = path.join(dir, filename);
        const stats = fs.statSync(filePath);
        return {
          filename,
          size: stats.size,
          createdAt: stats.birthtime.toISOString() || stats.mtime.toISOString(),
        };
      } catch {
        return null;
      }
    })
    .filter((b): b is BackupFileInfo => b !== null)
    .sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime());

  return backups;
}

/**
 * Validates filename and returns the verified absolute path within the backups directory.
 * Defends against path traversal attacks.
 */
export function getBackupFilePath(filename: string): string {
  const safeName = path.basename(filename);
  if (!safeName.startsWith('backup-') || !safeName.endsWith('.sql') || safeName.includes('..')) {
    throw notFound('Backup file');
  }

  const dir = getBackupsDir();
  const filePath = path.join(dir, safeName);
  if (!fs.existsSync(filePath)) {
    throw notFound('Backup file');
  }

  return filePath;
}

/**
 * Deletes a backup file from the backups directory.
 */
export function deleteBackupFile(filename: string): void {
  const filePath = getBackupFilePath(filename);
  try {
    fs.unlinkSync(filePath);
  } catch (err: unknown) {
    throw unprocessable('FILE_DELETE_FAILED', 'Could not delete backup file', { error: String(err) });
  }
}

/**
 * Returns the directory for temporary backup files (e.g. during upload & restore).
 * Ensures the temporary directory exists.
 */
export function getBackupTmpDir(): string {
  const dir = path.join(getBackupsDir(), 'tmp');
  if (!fs.existsSync(dir)) {
    fs.mkdirSync(dir, { recursive: true });
  }
  return dir;
}

/**
 * Restores the PostgreSQL database from a chosen SQL file path using psql.
 * 1. Terminates other active database connections to avoid lock contention.
 * 2. Spawns psql with the target SQL dump file.
 */
export async function executeDatabaseRestore(filePath: string): Promise<void> {
  if (!fs.existsSync(filePath)) {
    throw notFound('Backup file to restore');
  }

  // Terminate active PostgreSQL connections to target database (except this session)
  try {
    await pool.query(`
      SELECT pg_terminate_backend(pid)
      FROM pg_stat_activity
      WHERE datname = current_database() AND pid <> pg_backend_pid();
    `);
  } catch (termErr) {
    console.warn('Failed to terminate active PostgreSQL connections before restore:', termErr);
  }

  const parsedUrl = new URL(env.DATABASE_URL);
  const psqlCmd = getPsqlCommand();

  const pgEnv: NodeJS.ProcessEnv = {
    ...process.env,
    PGPASSWORD: decodeURIComponent(parsedUrl.password || ''),
  };

  const args = [
    '--dbname',
    env.DATABASE_URL,
    '-f',
    filePath,
  ];

  return new Promise((resolve, reject) => {
    const child = spawn(psqlCmd, args, { env: pgEnv });

    let stderr = '';
    let stdout = '';
    child.stdout.on('data', (chunk) => {
      stdout += chunk.toString();
    });
    child.stderr.on('data', (chunk) => {
      stderr += chunk.toString();
    });

    child.on('error', (err) => {
      reject(new Error(`Failed to spawn psql (${psqlCmd}): ${err.message}`));
    });

    child.on('close', (code) => {
      if (code !== 0) {
        reject(new Error(`Database restore failed with exit code ${code}: ${stderr || stdout || 'Unknown error'}`));
        return;
      }
      resolve();
    });
  });
}

/**
 * Restores the PostgreSQL database from a server-stored backup file by filename.
 */
export async function restoreDatabaseBackup(filename: string): Promise<void> {
  const filePath = getBackupFilePath(filename);
  await executeDatabaseRestore(filePath);
}

/**
 * Restores the PostgreSQL database from an uploaded temporary SQL file,
 * guaranteeing the temporary file is deleted immediately after success or failure.
 */
export async function restoreUploadedDatabaseBackup(uploadedFilePath: string): Promise<void> {
  try {
    await executeDatabaseRestore(uploadedFilePath);
  } finally {
    if (fs.existsSync(uploadedFilePath)) {
      try {
        fs.unlinkSync(uploadedFilePath);
      } catch (err) {
        console.warn(`Failed to clean up temporary uploaded backup file "${uploadedFilePath}":`, err);
      }
    }
  }
}
