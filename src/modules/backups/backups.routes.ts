import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { Router, type RequestHandler } from 'express';
import multer, { MulterError } from 'multer';
import { z } from 'zod';
import { AppError, badRequest } from '../../lib/errors.js';
import { ROLES } from '../../lib/rbac.js';
import { requireRole } from '../../middleware/auth.js';
import {
  createDatabaseBackup,
  deleteBackupFile,
  getBackupFilePath,
  getBackupTmpDir,
  getBackupsDir,
  listBackups,
  restoreDatabaseBackup,
  restoreUploadedDatabaseBackup,
} from './backups.service.js';

export const backupsRouter = Router();

// Restrict all backup management operations strictly to Admins
backupsRouter.use(requireRole(ROLES.ADMIN));

const MAX_BACKUP_BYTES = 500 * 1024 * 1024; // 500MB maximum snapshot size

const uploadBackupStorage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    try {
      const tmpDir = getBackupTmpDir();
      cb(null, tmpDir);
    } catch (err) {
      cb(err as Error, '');
    }
  },
  filename: (_req, _file, cb) => {
    const unique = `upload-${Date.now()}-${crypto.randomBytes(8).toString('hex')}.sql`;
    cb(null, unique);
  },
});

const uploadRestore = multer({
  storage: uploadBackupStorage,
  limits: { fileSize: MAX_BACKUP_BYTES, files: 1 },
  fileFilter: (_req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase();
    if (ext !== '.sql') {
      return cb(badRequest('INVALID_FILE_TYPE', 'Only .sql files are allowed for database restore'));
    }
    cb(null, true);
  },
});

const handleUploadRestore: RequestHandler = (req, res, next) => {
  uploadRestore.single('file')(req, res, (err: unknown) => {
    if (!err) {
      next();
      return;
    }
    if (err instanceof MulterError && err.code === 'LIMIT_FILE_SIZE') {
      next(new AppError(413, 'FILE_TOO_LARGE', `Backup file must be ${MAX_BACKUP_BYTES / (1024 * 1024)}MB or smaller`));
      return;
    }
    next(err);
  });
};

const restoreBodySchema = z.object({
  filename: z.string().trim().min(1, 'Backup filename is required'),
});

/**
 * GET /api/backups (or /api/v1/backups)
 * List all backup files in backups directory with size, creation date, and directory path.
 */
backupsRouter.get('/', (_req, res) => {
  const backups = listBackups();
  res.json({
    data: backups,
    total: backups.length,
    directory: getBackupsDir(),
  });
});

/**
 * POST /api/backups/manual (or /api/v1/backups/manual)
 * Trigger a backup immediately and save to backups directory.
 */
backupsRouter.post('/manual', async (_req, res, next) => {
  try {
    const backup = await createDatabaseBackup();
    res.status(201).json({
      success: true,
      message: 'Database backup created successfully.',
      data: backup,
    });
  } catch (err) {
    next(err);
  }
});

/**
 * POST /api/backups/restore (or /api/v1/backups/restore)
 * Terminate active connections and restore database from selected SQL backup.
 */
backupsRouter.post('/restore', async (req, res, next) => {
  try {
    const { filename } = restoreBodySchema.parse(req.body);
    await restoreDatabaseBackup(filename);
    res.json({
      success: true,
      message: `Database restored successfully from "${filename}".`,
    });
  } catch (err) {
    next(err);
  }
});

/**
 * POST /api/backups/restore-upload (or /api/v1/backups/restore-upload)
 * Receives an uploaded .sql file, terminates active DB sessions, and overwrites DB with psql.
 * Cleans up temporary file immediately after completion.
 */
backupsRouter.post('/restore-upload', handleUploadRestore, async (req, res, next) => {
  if (!req.file) {
    return next(badRequest('FILE_REQUIRED', 'A .sql backup file must be provided in the "file" field'));
  }

  try {
    await restoreUploadedDatabaseBackup(req.file.path);
    res.json({
      success: true,
      message: 'Database restored successfully from uploaded file.',
    });
  } catch (err) {
    if (req.file?.path && fs.existsSync(req.file.path)) {
      try {
        fs.unlinkSync(req.file.path);
      } catch {}
    }
    next(err);
  }
});

/**
 * GET /api/backups/download/:filename (or /api/v1/backups/download/:filename)
 * Stream the requested backup file to the client for download.
 */
backupsRouter.get('/download/:filename', (req, res, next) => {
  try {
    const filePath = getBackupFilePath(req.params.filename);
    const safeFilename = req.params.filename;

    res.download(filePath, safeFilename, (err) => {
      if (err && !res.headersSent) {
        next(err);
      }
    });
  } catch (err) {
    next(err);
  }
});

/**
 * DELETE /api/backups/:filename (or /api/v1/backups/:filename)
 * Optional file deletion endpoint for storage maintenance.
 */
backupsRouter.delete('/:filename', (req, res, next) => {
  try {
    deleteBackupFile(req.params.filename);
    res.json({ success: true, message: `Backup "${req.params.filename}" was deleted.` });
  } catch (err) {
    next(err);
  }
});
