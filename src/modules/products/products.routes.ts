import { Router } from 'express';
import { z } from 'zod';
import { idParamSchema } from '../../lib/http.js';
import { requireIdempotencyKey, runIdempotent } from '../../lib/idempotency.js';
import { ROLES } from '../../lib/rbac.js';
import { requirePermission, requireRole } from '../../middleware/auth.js';
import { acceptExcelUpload, requireExcelFile } from '../../lib/excel.js';
import { parseProductWorkbook } from './products.import.js';
import { barcodeSchema, createProductSchema, listProductsQuerySchema, updateProductSchema } from './products.schemas.js';
import {
  createProduct,
  findProductsByBarcode,
  getProduct,
  importProducts,
  listProducts,
  softDeleteProduct,
  toggleProductIssue,
  updateProduct,
} from './products.service.js';

export const productsRouter = Router();

const toggleIssueSchema = z
  .object({
    hasIssue: z.boolean().optional(),
  })
  .optional();

productsRouter.get('/', requireRole(ROLES.ALL), async (req, res) => {
  const query = listProductsQuerySchema.parse(req.query);
  res.json(await listProducts(query));
});

productsRouter.get('/by-barcode', requireRole(ROLES.ALL), async (req, res) => {
  const { barcode } = z.object({ barcode: barcodeSchema }).parse(req.query);
  res.json({ items: await findProductsByBarcode(barcode) });
});

productsRouter.post(
  '/import',
  requireRole(ROLES.MANAGERS),
  requireIdempotencyKey,
  acceptExcelUpload,
  async (req, res) => {
    const file = requireExcelFile(req.file);
    const rows = parseProductWorkbook(file.buffer);
    await runIdempotent(
      req,
      res,
      'products.import',
      async (tx) => ({ status: 200, body: await importProducts(tx, rows) }),
      { sha256: file.sha256, originalname: file.originalname, rows: rows.length },
    );
  },
);

productsRouter.get('/:id', requireRole(ROLES.ALL), async (req, res) => {
  const { id } = idParamSchema.parse(req.params);
  res.json(await getProduct(id));
});

productsRouter.post('/', requireRole(ROLES.MANAGERS), requireIdempotencyKey, async (req, res) => {
  const input = createProductSchema.parse(req.body);
  await runIdempotent(req, res, 'products.create', async (tx) => ({
    status: 201,
    body: await createProduct(tx, input),
  }));
});

productsRouter.patch('/:id/issue', requireRole(ROLES.ALL), async (req, res) => {
  const { id } = idParamSchema.parse(req.params);
  const body = toggleIssueSchema.parse(req.body);
  res.json(await toggleProductIssue(id, body?.hasIssue));
});

productsRouter.patch('/:id', requireRole(ROLES.ALL), async (req, res) => {
  const { id } = idParamSchema.parse(req.params);
  const input = updateProductSchema.parse(req.body);
  res.json(await updateProduct(id, input));
});

productsRouter.delete('/:id', requirePermission('DELETE_RECORDS'), async (req, res) => {
  const { id } = idParamSchema.parse(req.params);
  await softDeleteProduct(id);
  res.status(204).end();
});
