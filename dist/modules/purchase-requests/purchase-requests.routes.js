import { Router } from 'express';
import { getActor, idParamSchema } from '../../lib/http.js';
import { requireIdempotencyKey, runIdempotent } from '../../lib/idempotency.js';
import { ROLES } from '../../lib/rbac.js';
import { requirePermission, requireRole } from '../../middleware/auth.js';
import { cancelPurchaseRequestQuerySchema, createPurchaseRequestSchema, listPurchaseRequestsQuerySchema, } from './purchase-requests.schemas.js';
import { cancelPurchaseRequest, createPurchaseRequest, listPurchaseRequests } from './purchase-requests.service.js';
export const purchaseRequestsRouter = Router();
purchaseRequestsRouter.use(requireRole(ROLES.ALL));
purchaseRequestsRouter.get('/', async (req, res) => {
    const query = listPurchaseRequestsQuerySchema.parse(req.query);
    res.json(await listPurchaseRequests(getActor(req), query));
});
purchaseRequestsRouter.post('/', requireIdempotencyKey, async (req, res) => {
    const actor = getActor(req);
    const input = createPurchaseRequestSchema.parse(req.body);
    await runIdempotent(req, res, 'purchase_requests.create', async (tx) => ({
        status: 201,
        body: await createPurchaseRequest(tx, actor, input),
    }));
});
/** Cancels (never hard-deletes) a pending request. */
purchaseRequestsRouter.delete('/:id', requirePermission('DELETE_RECORDS'), async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const { version } = cancelPurchaseRequestQuerySchema.parse(req.query);
    res.json(await cancelPurchaseRequest(getActor(req), id, version));
});
