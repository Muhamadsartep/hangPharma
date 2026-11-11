import { unprocessable } from '../../lib/errors.js';
import { cellToString, normalizeHeader, readFirstSheet } from '../../lib/excel.js';
import { catalogRowSchema } from './products.schemas.js';
export const MAX_IMPORT_ROWS = 10_000;
const HEADER_MAP = {
    barcode: 'barcode',
    'item name': 'itemName',
    itemname: 'itemName',
    'trade name': 'tradeName',
    tradename: 'tradeName',
};
function normalizeBarcode(raw) {
    return raw.replace(/\s+/g, '');
}
export function parseProductWorkbook(buffer) {
    const matrix = readFirstSheet(buffer);
    const headerRow = matrix[0];
    if (!headerRow || headerRow.length === 0)
        throw unprocessable('EXCEL_HEADERS', 'Missing header row');
    const index = {};
    for (let col = 0; col < headerRow.length; col++) {
        const mapped = HEADER_MAP[normalizeHeader(cellToString(headerRow[col]))];
        if (mapped !== undefined && index[mapped] === undefined)
            index[mapped] = col;
    }
    if (index.barcode === undefined || index.itemName === undefined || index.tradeName === undefined) {
        throw unprocessable('EXCEL_HEADERS', 'Header row must include columns: Barcode, Item Name, Trade Name', { found: headerRow.map((c) => cellToString(c)).filter(Boolean) });
    }
    const dataRows = matrix.slice(1);
    if (dataRows.length > MAX_IMPORT_ROWS) {
        throw unprocessable('EXCEL_TOO_LARGE', `Excel may contain at most ${MAX_IMPORT_ROWS} data rows`);
    }
    const errors = [];
    const rows = [];
    for (let i = 0; i < dataRows.length; i++) {
        const excelRow = i + 2;
        const line = dataRows[i];
        if (!line)
            continue;
        const barcode = normalizeBarcode(cellToString(line[index.barcode]));
        const itemName = cellToString(line[index.itemName]);
        const tradeName = cellToString(line[index.tradeName]);
        if (!barcode && !itemName && !tradeName)
            continue;
        const parsed = catalogRowSchema.safeParse({ barcode, itemName, tradeName });
        if (!parsed.success) {
            const first = parsed.error.issues[0];
            errors.push({ row: excelRow, message: first?.message ?? 'Invalid row' });
            continue;
        }
        rows.push(parsed.data);
    }
    if (errors.length > 0) {
        throw unprocessable('EXCEL_ROWS', 'Excel contains invalid rows; file was rejected', {
            errors: errors.slice(0, 50),
            errorCount: errors.length,
        });
    }
    if (rows.length === 0)
        throw unprocessable('EXCEL_EMPTY', 'Excel contains no product rows');
    return rows;
}
