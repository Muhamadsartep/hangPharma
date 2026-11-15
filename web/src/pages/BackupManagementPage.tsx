import {
  Calendar,
  Clock,
  Database,
  Download,
  FileCode2,
  HardDrive,
  Loader2,
  Play,
  RotateCcw,
  RotateCw,
  ShieldCheck,
  Trash2,
  Upload,
} from 'lucide-react';
import { useEffect, useRef, useState } from 'react';
import { ConfirmModal } from '../components/ConfirmModal';
import { PageHeader } from '../components/PageHeader';
import { toast } from '../components/toast.store';
import {
  deleteBackup,
  downloadBackup,
  listBackups,
  restoreBackup,
  restoreUploadedBackup,
  triggerManualBackup,
  type BackupFile,
} from '../features/backups/backups.api';
import { ApiError, NetworkError } from '../lib/api';

function formatBytes(bytes: number): string {
  if (bytes === 0) return '0 B';
  const k = 1024;
  const sizes = ['B', 'KB', 'MB', 'GB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return `${parseFloat((bytes / Math.pow(k, i)).toFixed(2))} ${sizes[i]}`;
}

function formatDate(iso: string): string {
  try {
    const d = new Date(iso);
    return new Intl.DateTimeFormat(undefined, {
      dateStyle: 'medium',
      timeStyle: 'short',
    }).format(d);
  } catch {
    return iso;
  }
}

export default function BackupManagementPage() {
  const [backups, setBackups] = useState<BackupFile[]>([]);
  const [backupDir, setBackupDir] = useState<string>('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [isBackingUp, setIsBackingUp] = useState(false);
  const [downloadingFile, setDownloadingFile] = useState<string | null>(null);
  const [fileToDelete, setFileToDelete] = useState<BackupFile | null>(null);
  const [isDeleting, setIsDeleting] = useState(false);
  const [fileToRestore, setFileToRestore] = useState<BackupFile | null>(null);
  const [uploadedFileToRestore, setUploadedFileToRestore] = useState<File | null>(null);
  const [isRestoring, setIsRestoring] = useState(false);
  const [reloadToken, setReloadToken] = useState(0);

  const fileInputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    let active = true;
    const controller = new AbortController();
    setLoading(true);
    setError(null);

    listBackups(controller.signal)
      .then((res) => {
        if (!active) return;
        setBackups(res.data);
        if (res.directory) setBackupDir(res.directory);
        setLoading(false);
      })
      .catch((err: unknown) => {
        if (!active || controller.signal.aborted) return;
        setLoading(false);
        if (err instanceof NetworkError) {
          setError('Offline: Unable to load backup list.');
        } else if (err instanceof ApiError) {
          setError(err.message);
        } else {
          setError('Failed to load backup files.');
        }
      });

    return () => {
      active = false;
      controller.abort();
    };
  }, [reloadToken]);

  const handleManualBackup = async () => {
    if (isBackingUp) return;
    setIsBackingUp(true);

    try {
      const newBackup = await triggerManualBackup();
      toast.success(`Backup created: ${newBackup.filename} (${formatBytes(newBackup.size)})`);
      setReloadToken((n) => n + 1);
    } catch (err: unknown) {
      const msg = err instanceof ApiError ? err.message : 'Manual backup failed. Please check server logs.';
      toast.error(msg);
    } finally {
      setIsBackingUp(false);
    }
  };

  const handleDownload = async (filename: string) => {
    if (downloadingFile) return;
    setDownloadingFile(filename);

    try {
      await downloadBackup(filename);
      toast.success(`Downloaded ${filename}`);
    } catch {
      toast.error(`Could not download ${filename}`);
    } finally {
      setDownloadingFile(null);
    }
  };

  const handleDelete = async (filename: string) => {
    setIsDeleting(true);
    try {
      await deleteBackup(filename);
      setBackups((prev) => prev.filter((b) => b.filename !== filename));
      toast.success(`Removed backup "${filename}".`);
      setFileToDelete(null);
    } catch (err: unknown) {
      toast.error(err instanceof ApiError ? err.message : 'Could not delete backup file.');
    } finally {
      setIsDeleting(false);
    }
  };

  const handleRestore = async (filename: string) => {
    setIsRestoring(true);
    try {
      await restoreBackup(filename);
      toast.success('Database restored successfully! Reloading application...');
      // Give short delay so the toast is visible before page reload
      setTimeout(() => {
        window.location.reload();
      }, 1500);
    } catch (err: unknown) {
      setIsRestoring(false);
      setFileToRestore(null);
      const msg = err instanceof ApiError ? err.message : 'Database restore failed. Check server logs.';
      toast.error(msg);
    }
  };

  const handleFileSelect = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    if (!file.name.toLowerCase().endsWith('.sql')) {
      toast.error('Only .sql database backup files are supported.');
      if (fileInputRef.current) fileInputRef.current.value = '';
      return;
    }

    setUploadedFileToRestore(file);
  };

  const handleRestoreUpload = async (file: File) => {
    setIsRestoring(true);
    try {
      await restoreUploadedBackup(file);
      toast.success('Database restored successfully from local backup! Reloading application...');
      setTimeout(() => {
        window.location.reload();
      }, 1500);
    } catch (err: unknown) {
      setIsRestoring(false);
      setUploadedFileToRestore(null);
      if (fileInputRef.current) fileInputRef.current.value = '';
      const msg = err instanceof ApiError ? err.message : 'Database restore from uploaded file failed. Check server logs.';
      toast.error(msg);
    }
  };

  return (
    <div className="space-y-6 max-w-6xl mx-auto pb-12">
      {/* Hidden file picker for local .sql restore */}
      <input
        ref={fileInputRef}
        type="file"
        accept=".sql"
        onChange={handleFileSelect}
        className="hidden"
      />

      <PageHeader
        title="Database Backups"
        actions={
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={() => setReloadToken((n) => n + 1)}
              disabled={loading || isBackingUp || isRestoring}
              aria-label="Refresh backups"
              className="inline-flex size-10 items-center justify-center rounded-xl border border-slate-200 bg-white text-slate-600 hover:bg-slate-50 transition shadow-2xs disabled:opacity-50"
            >
              <RotateCw className={`size-4 ${loading ? 'animate-spin text-emerald-600' : ''}`} />
            </button>
            <button
              type="button"
              onClick={() => fileInputRef.current?.click()}
              disabled={isRestoring || isBackingUp}
              className="inline-flex h-10 items-center gap-2 rounded-xl border border-slate-200 bg-white px-3.5 text-xs sm:text-sm font-semibold text-slate-700 shadow-2xs hover:bg-slate-50 hover:border-slate-300 transition disabled:opacity-60"
            >
              <Upload className="size-4 text-slate-500" />
              <span>Upload & Restore</span>
            </button>
            <button
              type="button"
              onClick={() => void handleManualBackup()}
              disabled={isBackingUp || isRestoring}
              className="inline-flex h-10 items-center gap-2 rounded-xl bg-emerald-600 px-4 text-xs sm:text-sm font-semibold text-white shadow-sm hover:bg-emerald-700 transition disabled:opacity-60"
            >
              {isBackingUp ? (
                <>
                  <Loader2 className="size-4 animate-spin" aria-hidden="true" />
                  <span>Creating Backup...</span>
                </>
              ) : (
                <>
                  <Play className="size-4 fill-white" aria-hidden="true" />
                  <span>Run Manual Backup</span>
                </>
              )}
            </button>
          </div>
        }
      />

      {/* Info / Status Banner */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-3 sm:gap-4">
        <div className="rounded-2xl border border-slate-200/80 bg-white p-4 shadow-sm flex items-start gap-3.5">
          <div className="size-10 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center shrink-0 border border-emerald-100">
            <Clock className="size-5" />
          </div>
          <div>
            <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Schedule</p>
            <p className="text-sm font-bold text-slate-900 mt-0.5">Daily at 2:00 AM</p>
            <p className="text-xs text-slate-500 mt-0.5">Automated cron job via node-cron</p>
          </div>
        </div>

        <div className="rounded-2xl border border-slate-200/80 bg-white p-4 shadow-sm flex items-start gap-3.5">
          <div className="size-10 rounded-xl bg-sky-50 text-sky-600 flex items-center justify-center shrink-0 border border-sky-100">
            <HardDrive className="size-5" />
          </div>
          <div className="min-w-0 flex-1">
            <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Storage Destination</p>
            <p className="text-sm font-bold text-slate-900 mt-0.5 truncate font-mono text-[13px]" title={backupDir || 'Local Server /backups'}>
              {backupDir || 'Local Server /backups'}
            </p>
            <p className="text-xs text-slate-500 mt-0.5">{backups.length} stored {backups.length === 1 ? 'snapshot' : 'snapshots'}</p>
          </div>
        </div>

        <div className="rounded-2xl border border-slate-200/80 bg-white p-4 shadow-sm flex items-start gap-3.5">
          <div className="size-10 rounded-xl bg-indigo-50 text-indigo-600 flex items-center justify-center shrink-0 border border-indigo-100">
            <ShieldCheck className="size-5" />
          </div>
          <div>
            <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Security & Integrity</p>
            <p className="text-sm font-bold text-slate-900 mt-0.5">Full SQL Export</p>
            <p className="text-xs text-slate-500 mt-0.5">Admin-only restricted access</p>
          </div>
        </div>
      </div>

      {/* Main Content Area */}
      <div className="rounded-2xl border border-slate-200/80 bg-white shadow-sm overflow-hidden">
        {error && (
          <div className="p-4 bg-rose-50 border-b border-rose-100 text-rose-700 text-sm flex items-center justify-between">
            <span>{error}</span>
            <button
              type="button"
              onClick={() => setReloadToken((n) => n + 1)}
              className="text-xs font-semibold underline hover:text-rose-800"
            >
              Retry
            </button>
          </div>
        )}

        {loading ? (
          <div className="p-12 text-center text-sm text-slate-500 flex flex-col items-center justify-center gap-2">
            <Loader2 className="size-6 animate-spin text-emerald-600" />
            <p>Scanning backups directory...</p>
          </div>
        ) : backups.length === 0 ? (
          <div className="p-12 text-center">
            <Database className="size-12 text-slate-300 mx-auto mb-3" />
            <h3 className="text-base font-semibold text-slate-800">No Backups Found</h3>
            <p className="text-xs text-slate-500 mt-1 max-w-sm mx-auto">
              Automated backups will trigger daily at 2:00 AM, or you can run a manual backup immediately using the button above.
            </p>
            <button
              type="button"
              onClick={() => void handleManualBackup()}
              disabled={isBackingUp}
              className="mt-4 inline-flex items-center gap-2 rounded-xl bg-emerald-600 px-4 py-2 text-xs font-semibold text-white shadow-sm hover:bg-emerald-700 transition"
            >
              <Play className="size-3.5 fill-white" />
              <span>Create First Backup</span>
            </button>
          </div>
        ) : (
          <>
            {/* Mobile View: Cards */}
            <div className="divide-y divide-slate-100 sm:hidden">
              {backups.map((b) => (
                <div key={b.filename} className="p-4 space-y-3">
                  <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0 flex-1 flex items-start gap-2.5">
                      <div className="size-8 rounded-lg bg-emerald-50 text-emerald-600 flex items-center justify-center shrink-0 mt-0.5">
                        <FileCode2 className="size-4" />
                      </div>
                      <div className="min-w-0 flex-1">
                        <p className="text-xs font-semibold text-slate-900 break-all leading-snug">
                          {b.filename}
                        </p>
                        <div className="flex items-center gap-2 mt-1 text-[11px] text-slate-500">
                          <span className="font-semibold text-slate-700">{formatBytes(b.size)}</span>
                          <span>·</span>
                          <span>{formatDate(b.createdAt)}</span>
                        </div>
                      </div>
                    </div>
                  </div>

                  <div className="flex items-center justify-end gap-2 pt-1 border-t border-slate-50">
                    <button
                      type="button"
                      onClick={() => setFileToRestore(b)}
                      disabled={isRestoring || downloadingFile === b.filename}
                      className="inline-flex h-8 items-center gap-1.5 rounded-lg border border-rose-200 bg-rose-50 px-2.5 text-xs font-semibold text-rose-700 hover:bg-rose-100 hover:border-rose-300 transition shadow-2xs disabled:opacity-50"
                    >
                      <RotateCcw className="size-3.5 text-rose-600" />
                      <span>Restore</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => void handleDownload(b.filename)}
                      disabled={downloadingFile === b.filename || isRestoring}
                      className="inline-flex h-8 items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-700 hover:bg-slate-50 hover:text-emerald-700 transition shadow-2xs disabled:opacity-50"
                    >
                      {downloadingFile === b.filename ? (
                        <Loader2 className="size-3.5 animate-spin" />
                      ) : (
                        <Download className="size-3.5" />
                      )}
                      <span>Download</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => setFileToDelete(b)}
                      disabled={isRestoring}
                      title="Delete backup"
                      className="inline-flex size-8 items-center justify-center rounded-lg text-slate-400 hover:bg-rose-50 hover:text-rose-600 transition disabled:opacity-50"
                    >
                      <Trash2 className="size-3.5" />
                    </button>
                  </div>
                </div>
              ))}
            </div>

            {/* Desktop View: Table */}
            <div className="hidden sm:block overflow-x-auto">
              <table className="min-w-full text-start text-sm">
                <thead className="bg-slate-50 text-xs font-semibold uppercase tracking-wide text-slate-500 border-b border-slate-200">
                  <tr>
                    <th className="px-5 py-3.5 text-start font-semibold">Backup File</th>
                    <th className="px-5 py-3.5 text-start font-semibold">File Size</th>
                    <th className="px-5 py-3.5 text-start font-semibold">Created Timestamp</th>
                    <th className="px-5 py-3.5 text-end font-semibold">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {backups.map((b) => (
                    <tr key={b.filename} className="hover:bg-slate-50/70 transition-colors">
                      <td className="px-5 py-3.5">
                        <div className="flex items-center gap-3">
                          <div className="size-9 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center shrink-0 border border-emerald-100/60">
                            <FileCode2 className="size-4.5" />
                          </div>
                          <div>
                            <span className="font-semibold text-slate-900 text-sm font-mono">
                              {b.filename}
                            </span>
                            <span className="block text-[11px] text-slate-400">PostgreSQL Plaintext SQL Dump</span>
                          </div>
                        </div>
                      </td>
                      <td className="px-5 py-3.5 whitespace-nowrap">
                        <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-semibold bg-slate-100 text-slate-700">
                          {formatBytes(b.size)}
                        </span>
                      </td>
                      <td className="px-5 py-3.5 whitespace-nowrap text-slate-600 text-xs">
                        <div className="flex items-center gap-1.5">
                          <Calendar className="size-3.5 text-slate-400" />
                          <span>{formatDate(b.createdAt)}</span>
                        </div>
                      </td>
                      <td className="px-5 py-3.5 whitespace-nowrap text-end">
                        <div className="inline-flex items-center gap-2">
                          <button
                            type="button"
                            onClick={() => setFileToRestore(b)}
                            disabled={isRestoring || downloadingFile === b.filename}
                            className="inline-flex h-9 items-center gap-1.5 rounded-xl border border-rose-200 bg-rose-50 px-3 text-xs font-semibold text-rose-700 hover:bg-rose-100 hover:border-rose-300 transition shadow-2xs disabled:opacity-50"
                          >
                            <RotateCcw className="size-3.5 text-rose-600" />
                            <span>Restore</span>
                          </button>
                          <button
                            type="button"
                            onClick={() => void handleDownload(b.filename)}
                            disabled={downloadingFile === b.filename || isRestoring}
                            className="inline-flex h-9 items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 hover:text-emerald-700 hover:border-emerald-200 transition shadow-2xs disabled:opacity-50"
                          >
                            {downloadingFile === b.filename ? (
                              <Loader2 className="size-3.5 animate-spin" />
                            ) : (
                              <Download className="size-3.5 text-slate-500" />
                            )}
                            <span>Download</span>
                          </button>
                          <button
                            type="button"
                            onClick={() => setFileToDelete(b)}
                            disabled={isRestoring}
                            title="Delete backup"
                            className="inline-flex size-9 items-center justify-center rounded-xl text-slate-400 hover:bg-rose-50 hover:text-rose-600 hover:border hover:border-rose-200 transition disabled:opacity-50"
                          >
                            <Trash2 className="size-4" />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </>
        )}
      </div>

      {/* Delete Confirmation Modal */}
      <ConfirmModal
        open={Boolean(fileToDelete)}
        title="Delete Database Backup?"
        description={
          fileToDelete ? (
            <>
              Are you sure you want to permanently delete <span className="font-semibold text-slate-900">{fileToDelete.filename}</span> ({formatBytes(fileToDelete.size)}) from the server? This snapshot cannot be recovered.
            </>
          ) : undefined
        }
        confirmText="Delete Backup"
        variant="danger"
        busy={isDeleting}
        onClose={() => setFileToDelete(null)}
        onConfirm={async () => {
          if (fileToDelete) {
            await handleDelete(fileToDelete.filename);
          }
        }}
      />

      {/* Restore Confirmation Modal */}
      <ConfirmModal
        open={Boolean(fileToRestore)}
        title="DANGER: Restore Database?"
        description={
          fileToRestore ? (
            <div className="space-y-3">
              <p className="font-semibold text-rose-600">
                DANGER: This will wipe current live data and replace it entirely. You will be logged out. Are you absolutely sure?
              </p>
              <p className="text-xs text-slate-500">
                Selected snapshot: <span className="font-mono font-semibold text-slate-700">{fileToRestore.filename}</span> ({formatBytes(fileToRestore.size)})
              </p>
            </div>
          ) : undefined
        }
        confirmText="Wipe & Restore Database"
        variant="danger"
        busy={isRestoring}
        onClose={() => {
          if (!isRestoring) setFileToRestore(null);
        }}
        onConfirm={async () => {
          if (fileToRestore) {
            await handleRestore(fileToRestore.filename);
          }
        }}
      />

      {/* Upload & Restore Confirmation Modal */}
      <ConfirmModal
        open={Boolean(uploadedFileToRestore)}
        title="DANGER: Restore Database from Local File?"
        description={
          uploadedFileToRestore ? (
            <div className="space-y-3">
              <p className="font-semibold text-rose-600">
                DANGER: This will wipe current live data and replace it entirely. You will be logged out. Are you absolutely sure?
              </p>
              <p className="text-xs text-slate-500">
                Selected local file: <span className="font-mono font-semibold text-slate-700">{uploadedFileToRestore.name}</span> ({formatBytes(uploadedFileToRestore.size)})
              </p>
            </div>
          ) : undefined
        }
        confirmText="Wipe & Restore Database"
        variant="danger"
        busy={isRestoring}
        onClose={() => {
          if (!isRestoring) {
            setUploadedFileToRestore(null);
            if (fileInputRef.current) fileInputRef.current.value = '';
          }
        }}
        onConfirm={async () => {
          if (uploadedFileToRestore) {
            await handleRestoreUpload(uploadedFileToRestore);
          }
        }}
      />

      {/* Full-screen un-closable loading overlay during restore */}
      {isRestoring && (
        <div
          role="alertdialog"
          aria-modal="true"
          aria-labelledby="restore-overlay-title"
          className="fixed inset-0 z-50 flex flex-col items-center justify-center bg-slate-950/85 backdrop-blur-md p-6 text-center text-white select-none animate-in fade-in duration-200"
        >
          <div className="size-16 rounded-2xl bg-rose-500/20 text-rose-400 border border-rose-500/30 flex items-center justify-center mb-4 shadow-lg shadow-rose-950/50">
            <Loader2 className="size-8 animate-spin" />
          </div>
          <h2 id="restore-overlay-title" className="text-xl font-bold tracking-tight text-white mb-2">
            Restoring Database Snapshot...
          </h2>
          <p className="text-sm text-slate-300 max-w-md leading-relaxed">
            Overwriting live database data from the selected snapshot. Please do not close, refresh, or navigate away from this page until the operation completes.
          </p>
          <div className="mt-4 flex items-center gap-2 text-xs font-mono text-rose-300/80 bg-rose-950/40 border border-rose-900/50 rounded-lg px-3 py-1.5">
            <span className="size-2 rounded-full bg-rose-500 animate-ping" />
            <span>Active sessions terminated · Executing PostgreSQL restore</span>
          </div>
        </div>
      )}
    </div>
  );
}
