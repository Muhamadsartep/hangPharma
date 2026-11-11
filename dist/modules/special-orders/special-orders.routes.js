import { Router } from 'express';
import { getActor, idParamSchema } from '../../lib/http.js';
import { ROLES } from '../../lib/rbac.js';
import { requirePermission, requireRole } from '../../middleware/auth.js';
import { createSpecialOrderSchema, listSpecialOrdersQuerySchema, updateSpecialOrderSchema, updateSpecialOrderStatusSchema, } from './special-orders.schemas.js';
import { createSpecialOrder, deleteSpecialOrder, getSpecialOrder, listSpecialOrders, updateSpecialOrder, updateSpecialOrderStatus, } from './special-orders.service.js';
export const specialOrdersRouter = Router();
// Rare Items / Sourcing Tracker is accessible to all staff with ACCESS_SPECIAL_ORDERS or Admin
specialOrdersRouter.use(requirePermission('ACCESS_SPECIAL_ORDERS'));
specialOrdersRouter.get('/', async (req, res) => {
    const query = listSpecialOrdersQuerySchema.parse(req.query);
    res.json({ items: await listSpecialOrders(query) });
});
specialOrdersRouter.get('/:id', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    res.json(await getSpecialOrder(id));
});
specialOrdersRouter.post('/', async (req, res) => {
    const actor = getActor(req);
    const input = createSpecialOrderSchema.parse(req.body);
    const created = await createSpecialOrder(actor, input);
    res.status(201).json(created);
});
specialOrdersRouter.patch('/:id', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const input = updateSpecialOrderSchema.parse(req.body);
    res.json(await updateSpecialOrder(id, input));
});
specialOrdersRouter.patch('/:id/status', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const input = updateSpecialOrderStatusSchema.parse(req.body);
    res.json(await updateSpecialOrderStatus(id, input));
});
specialOrdersRouter.delete('/:id', requirePermission('DELETE_RECORDS'), async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    res.json(await deleteSpecialOrder(id));
});
