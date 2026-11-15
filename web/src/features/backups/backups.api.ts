import { z } from 'zod';
import { apiFetch, apiJson } from '../../lib/api';

export const backupFileSchema = z.object({
  filename: z.string(),
  size: z.number().int().nonnegative(),
  createdAt: z.string(),
});

export type BackupFile = z.infer<typeof backupFileSchema>;

const listBackupsResponseSchema = z.object({
  data: z.array(backupFileSchema),
  total: z.number().int().nonnegative(),
  directory: z.string().optional(),
});

export interface ListBackupsResult {
  data: BackupFile[];
  total: number;
  directory?: string;
}

const manualBackupResponseSchema = z.object({
  success: z.boolean(),
  message: z.string(),
  data: backupFileSchema,
});

const restoreResponseSchema = z.object({
  success: z.boolean(),
  message: z.string(),
});

/**
 * Fetches the list of database backup files, sorted newest first.
 */
export async function listBackups(signal?: AbortSignal): Promise<ListBackupsResult> {
  return apiJson('/backups', listBackupsResponseSchema, { signal });
}

/**
 * Triggers a manual database backup immediately on the server.
 */
export async function triggerManualBackup(): Promise<BackupFile> {
  const res = await apiJson('/backups/manual', manualBackupResponseSchema, { method: 'POST' });
  return res.data;
}

/**
 * Restores the database from a specified backup file.
 */
export async function restoreBackup(filename: string): Promise<void> {
  await apiJson('/backups/restore', restoreResponseSchema, {
    method: 'POST',
    body: { filename },
  });
}

/**
 * Uploads a local .sql file and overwrites the live database with it.
 */
export async function restoreUploadedBackup(file: File): Promise<void> {
  const body = new FormData();
  body.append('file', file);

  await apiJson('/backups/restore-upload', restoreResponseSchema, {
    method: 'POST',
    body,
  });
}

/**
 * Downloads a backup SQL file using the current authenticated session.
 */
export async function downloadBackup(filename: string): Promise<void> {
  const res = await apiFetch(`/backups/download/${encodeURIComponent(filename)}`);

  if (!res.ok) {
    throw new Error(`Failed to download backup: ${res.statusText}`);
  }

  const blob = await res.blob();
  const downloadUrl = window.URL.createObjectURL(blob);
  const anchor = document.createElement('a');
  anchor.href = downloadUrl;
  anchor.download = filename;
  document.body.appendChild(anchor);
  anchor.click();
  document.body.removeChild(anchor);
  window.URL.revokeObjectURL(downloadUrl);
}

/**
 * Deletes a backup file from the server.
 */
export async function deleteBackup(filename: string): Promise<void> {
  await apiFetch(`/backups/${encodeURIComponent(filename)}`, { method: 'DELETE' });
}
