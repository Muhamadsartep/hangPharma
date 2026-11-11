import { createHash } from 'node:crypto';
import type { RequestHandler } from 'express';
import multer, { MulterError } from 'multer';
import * as XLSX from 'xlsx';
import { AppError, badRequest, unprocessable } from './errors.js';

export const MAX_EXCEL_BYTES = 5 * 1024 * 1024;

const XLSX_MAGIC = Buffer.from([0x50, 0x4b]);
const XLS_MAGIC = Buffer.from([0xd0, 0xcf, 0x11, 0xe0]);

export interface ImportExcelFile {
  buffer: Buffer;
  originalname: string;
  sha256: string;
}

function isExcelBuffer(buf: Buffer): boolean {
  if (buf.length < 8) return false;
  return buf.subarray(0, 2).equals(XLSX_MAGIC) || buf.subarray(0, 4).equals(XLS_MAGIC);
}

export function normalizeHeader(raw: string): string {
  return raw.replace(/^\uFEFF/, '').trim().toLowerCase().replace(/[_-]+/g, ' ').replace(/\s+/g, ' ');
}

export function cellToString(value: unknown): string {
  if (value == null) return '';
  if (typeof value === 'string') return value.replace(/^\uFEFF/, '').trim();
  if (typeof value === 'number' && Number.isFinite(value)) return String(value);
  if (typeof value === 'boolean') return value ? 'true' : 'false';
  return '';
}

/** First sheet as a matrix of raw cells, blank rows dropped. Magic bytes are checked before parsing. */
export function readFirstSheet(buffer: Buffer): unknown[][] {
  if (!isExcelBuffer(buffer)) {
    throw badRequest('INVALID_EXCEL', 'File is not a valid .xls or .xlsx workbook');
  }

  let workbook: XLSX.WorkBook;
  try {
    workbook = XLSX.read(buffer, { type: 'buffer', cellDates: false, raw: false });
  } catch {
    throw badRequest('INVALID_EXCEL', 'Excel file could not be parsed');
  }

  const sheetName = workbook.SheetNames[0];
  const sheet = sheetName ? workbook.Sheets[sheetName] : undefined;
  if (!sheet) throw unprocessable('EXCEL_EMPTY', 'Workbook has no sheets');

  const value: unknown = XLSX.utils.sheet_to_json(sheet, { header: 1, defval: '', raw: false, blankrows: false });
  if (!Array.isArray(value)) return [];
  return value.filter((row): row is unknown[] => Array.isArray(row));
}

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: MAX_EXCEL_BYTES, files: 1, fields: 0 },
  fileFilter: (_req, file, cb) => {
    if (!/\.xlsx?$/i.test(file.originalname)) {
      cb(badRequest('INVALID_EXCEL', 'Only .xls and .xlsx files are accepted'));
      return;
    }
    cb(null, true);
  },
});

/** Reads a single `file` field. Rejects oversized / non-Excel uploads before the buffer is parsed. */
export const acceptExcelUpload: RequestHandler = (req, res, next) => {
  upload.single('file')(req, res, (err: unknown) => {
    if (!err) {
      next();
      return;
    }
    if (err instanceof MulterError && err.code === 'LIMIT_FILE_SIZE') {
      next(new AppError(413, 'FILE_TOO_LARGE', `Excel file must be ${MAX_EXCEL_BYTES / (1024 * 1024)}MB or smaller`));
      return;
    }
    next(err);
  });
};

export function requireExcelFile(file: Express.Multer.File | undefined): ImportExcelFile {
  if (!file || file.buffer.length === 0) throw badRequest('FILE_REQUIRED', 'Upload an Excel file in the `file` field');
  return {
    buffer: file.buffer,
    originalname: file.originalname,
    sha256: createHash('sha256').update(file.buffer).digest('hex'),
  };
}
