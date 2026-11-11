import { Router } from 'express';
import { acceptExcelUpload, requireExcelFile } from '../../lib/excel.js';
import { idParamSchema } from '../../lib/http.js';
import { requireIdempotencyKey, runIdempotent } from '../../lib/idempotency.js';
import { ROLES } from '../../lib/rbac.js';
import { requirePermission, requireRole } from '../../middleware/auth.js';
import { parseSupplierWorkbook } from './suppliers.import.js';
import {
  createSupplierSchema,
  deleteSupplierQuerySchema,
  listSuppliersQuerySchema,
  updateSupplierSchema,
} from './suppliers.schemas.js';
import {
  createSupplier,
  deleteSupplier,
  importSuppliers,
  listSupplierOptions,
  listSuppliers,
  updateSupplier,
} from './suppliers.service.js';

export const suppliersRouter = Router();

suppliersRouter.use(requireRole(ROLES.MANAGERS));

suppliersRouter.get('/', async (req, res) => {
  const query = listSuppliersQuerySchema.parse(req.query);
  res.json(await listSuppliers(query));
});

suppliersRouter.get('/options', async (_req, res) => {
  res.json(await listSupplierOptions());
});

suppliersRouter.post('/', requireIdempotencyKey, async (req, res) => {
  const input = createSupplierSchema.parse(req.body);
  await runIdempotent(req, res, 'suppliers.create', async (tx) => ({
    status: 201,
    body: await createSupplier(tx, input),
  }));
});

suppliersRouter.post('/import', requireIdempotencyKey, acceptExcelUpload, async (req, res) => {
  const file = requireExcelFile(req.file);
  const rows = parseSupplierWorkbook(file.buffer);
  await runIdempotent(
    req,
    res,
    'suppliers.import',
    async (tx) => ({ status: 200, body: await importSuppliers(tx, rows) }),
    { sha256: file.sha256, originalname: file.originalname, rows: rows.length },
  );
});

suppliersRouter.patch('/:id', async (req, res) => {
  const { id } = idParamSchema.parse(req.params);
  const input = updateSupplierSchema.parse(req.body);
  res.json(await updateSupplier(id, input));
});

suppliersRouter.delete('/:id', requirePermission('DELETE_RECORDS'), async (req, res) => {
  const { id } = idParamSchema.parse(req.params);
  const { version } = deleteSupplierQuerySchema.parse(req.query);
  await deleteSupplier(id, version);
  res.status(204).end();
});
