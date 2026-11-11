import { Router } from 'express';
import { getActor, idParamSchema } from '../../lib/http.js';
import { requireIdempotencyKey, runIdempotent } from '../../lib/idempotency.js';
import { ROLES } from '../../lib/rbac.js';
import { requirePermission, requireRole } from '../../middleware/auth.js';
import { generateInvoiceSchema, listInvoicesQuerySchema } from './invoices.schemas.js';
import { generateInvoice, getInvoice, listInvoices } from './invoices.service.js';
export const invoicesRouter = Router();
invoicesRouter.use(requirePermission('ACCESS_INVOICES'));
invoicesRouter.get('/', async (req, res) => {
    const query = listInvoicesQuerySchema.parse(req.query);
    res.json(await listInvoices(getActor(req), query));
});
invoicesRouter.get('/:id', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    res.json(await getInvoice(getActor(req), id));
});
invoicesRouter.post('/', requireIdempotencyKey, async (req, res) => {
    const actor = getActor(req);
    const input = generateInvoiceSchema.parse(req.body);
    await runIdempotent(req, res, 'invoices.generate', async (tx) => ({
        status: 201,
        body: await generateInvoice(tx, actor, input),
    }));
});
