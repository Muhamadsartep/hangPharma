import { Router } from 'express';
import { prisma } from '../../db/client.js';
import { getActor, idParamSchema } from '../../lib/http.js';
import { requireIdempotencyKey, runIdempotent } from '../../lib/idempotency.js';
import { ROLES } from '../../lib/rbac.js';
import { requirePermission, requireRole } from '../../middleware/auth.js';
import { createOrderSheetBatchSchema, createOrderSheetSchema, deleteOrderSheetQuerySchema, listOrderSheetsQuerySchema, moveToShortageSchema, updateOrderSheetSchema, } from './order-sheets.schemas.js';
import { createOrderSheet, createOrderSheetBatch, getOrderSheet, listOrderSheets, listPendingCreators, moveOrderSheetToShortage, softDeleteOrderSheet, updateOrderSheet, } from './order-sheets.service.js';
export const orderSheetsRouter = Router();
orderSheetsRouter.use(requireRole(ROLES.ALL));
orderSheetsRouter.get('/', async (req, res) => {
    const query = listOrderSheetsQuerySchema.parse(req.query);
    res.json(await listOrderSheets(getActor(req), query));
});
orderSheetsRouter.get('/creators', requireRole(ROLES.MANAGERS), async (_req, res) => {
    res.json(await listPendingCreators());
});
orderSheetsRouter.post('/:id/shortage', requireRole(ROLES.MANAGERS), requireIdempotencyKey, async (req, res) => {
    const actor = getActor(req);
    const { id } = idParamSchema.parse(req.params);
    const input = moveToShortageSchema.parse(req.body);
    await runIdempotent(req, res, 'order_sheets.move_to_shortage', async (tx) => ({ status: 200, body: await moveOrderSheetToShortage(tx, actor, id, input) }), { id, ...input });
});
orderSheetsRouter.get('/:id', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    res.json(await getOrderSheet(prisma, getActor(req), id));
});
orderSheetsRouter.post('/', requireIdempotencyKey, async (req, res) => {
    const actor = getActor(req);
    const input = createOrderSheetSchema.parse(req.body);
    await runIdempotent(req, res, 'order_sheets.create', async (tx) => ({
        status: 201,
        body: await createOrderSheet(tx, actor, input),
    }));
});
orderSheetsRouter.post('/batch', requireIdempotencyKey, async (req, res) => {
    const actor = getActor(req);
    const input = createOrderSheetBatchSchema.parse(req.body);
    await runIdempotent(req, res, 'order_sheets.create_batch', async (tx) => ({
        status: 201,
        body: await createOrderSheetBatch(tx, actor, input),
    }));
});
orderSheetsRouter.patch('/:id', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const input = updateOrderSheetSchema.parse(req.body);
    res.json(await updateOrderSheet(getActor(req), id, input));
});
orderSheetsRouter.delete('/:id', requirePermission('DELETE_RECORDS'), async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const { version } = deleteOrderSheetQuerySchema.parse(req.query);
    await softDeleteOrderSheet(getActor(req), id, version);
    res.status(204).end();
});
