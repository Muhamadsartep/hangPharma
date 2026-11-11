import { unprocessable } from '../../lib/errors.js';
import { cellToString, normalizeHeader, readFirstSheet } from '../../lib/excel.js';
import { addressSchema, contactInfoSchema, supplierNameSchema, type SupplierImportRow } from './suppliers.schemas.js';

export const MAX_SUPPLIER_IMPORT_ROWS = 10_000;
const HEADER_SCAN_ROWS = 10;

const NAME_HEADERS: ReadonlySet<string> = new Set([
  'supplier name',
  'supplier names',
  'supplier',
  'suppliers',
  'name',
  'vendor',
  'vendor name',
  'company',
  'company name',
  'warehouse',
  'warehouse name',
  'drug store',
  'store name',
  'اسم المورد',
  'المورد',
  'الاسم',
  'اسم الشركة',
  'ناو',
  'ناوی کۆمپانیا',
  'ناوی دابینکەر',
]);

const CONTACT_HEADERS: ReadonlySet<string> = new Set([
  'contact',
  'contact info',
  'contact information',
  'phone',
  'phone number',
  'mobile',
  'tel',
  'telephone',
  'الهاتف',
  'رقم الهاتف',
  'موبايل',
  'تەلەفۆن',
  'ژمارەی تەلەفۆن',
  'ژمارەی مۆبایل',
]);

const ADDRESS_HEADERS: ReadonlySet<string> = new Set(['address', 'location', 'city', 'العنوان', 'ناونیشان']);

interface Layout {
  firstDataRow: number;
  name: number;
  contactInfo: number | undefined;
  address: number | undefined;
}

function findColumn(row: readonly unknown[], accepted: ReadonlySet<string>): number | undefined {
  const col = row.findIndex((cell) => accepted.has(normalizeHeader(cellToString(cell))));
  return col === -1 ? undefined : col;
}

/**
 * Header row = first of the top rows containing a recognised name header. A header-less sheet is accepted
 * only when it has exactly one populated column (a plain list of names, as exported from the legacy system).
 */
function detectLayout(matrix: readonly unknown[][]): Layout {
  for (let r = 0; r < Math.min(HEADER_SCAN_ROWS, matrix.length); r++) {
    const row = matrix[r] ?? [];
    const name = findColumn(row, NAME_HEADERS);
    if (name !== undefined) {
      return {
        firstDataRow: r + 1,
        name,
        contactInfo: findColumn(row, CONTACT_HEADERS),
        address: findColumn(row, ADDRESS_HEADERS),
      };
    }
  }

  const populated = new Set<number>();
  for (const row of matrix) {
    row.forEach((cell, col) => {
      if (cellToString(cell)) populated.add(col);
    });
  }
  const [only] = populated;
  if (populated.size === 1 && only !== undefined) {
    return { firstDataRow: 0, name: only, contactInfo: undefined, address: undefined };
  }

  throw unprocessable(
    'EXCEL_HEADERS',
    'Could not find a supplier name column. Add a header named "Supplier Name" or "Name" (optional: "Contact", "Address").',
    { found: (matrix[0] ?? []).map((c) => cellToString(c)).filter(Boolean).slice(0, 20) },
  );
}

const cell = (row: readonly unknown[], col: number | undefined): string =>
  col === undefined ? '' : cellToString(row[col]);

export function parseSupplierWorkbook(buffer: Buffer): SupplierImportRow[] {
  const matrix = readFirstSheet(buffer);
  if (matrix.length === 0) throw unprocessable('EXCEL_EMPTY', 'Excel contains no rows');

  const layout = detectLayout(matrix);
  const dataRows = matrix.slice(layout.firstDataRow);
  if (dataRows.length > MAX_SUPPLIER_IMPORT_ROWS) {
    throw unprocessable('EXCEL_TOO_LARGE', `Excel may contain at most ${MAX_SUPPLIER_IMPORT_ROWS} data rows`);
  }

  const rows: SupplierImportRow[] = [];
  const errors: { row: number; message: string }[] = [];

  dataRows.forEach((line, i) => {
    const excelRow = layout.firstDataRow + i + 1;
    const rawName = cell(line, layout.name);
    if (!rawName.trim()) return;

    const name = supplierNameSchema.safeParse(rawName);
    const contactInfo = contactInfoSchema.safeParse(cell(line, layout.contactInfo));
    const address = addressSchema.safeParse(cell(line, layout.address));
    if (!name.success) errors.push({ row: excelRow, message: 'Supplier name is longer than 255 characters' });
    else if (!contactInfo.success) errors.push({ row: excelRow, message: 'Contact is longer than 255 characters' });
    else if (!address.success) errors.push({ row: excelRow, message: 'Address is longer than 500 characters' });
    else rows.push({ name: name.data, contactInfo: contactInfo.data, address: address.data });
  });

  if (errors.length > 0) {
    throw unprocessable('EXCEL_ROWS', 'Excel contains invalid rows; file was rejected', {
      errors: errors.slice(0, 50),
      errorCount: errors.length,
    });
  }
  if (rows.length === 0) throw unprocessable('EXCEL_EMPTY', 'Excel contains no supplier names');
  return rows;
}
