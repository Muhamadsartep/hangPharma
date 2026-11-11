import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { Router } from 'express';
import multer from 'multer';
import { prisma, withTx } from '../../db/client.js';
import { unprocessable } from '../../lib/errors.js';
import { getActor, idParamSchema } from '../../lib/http.js';
import { requireIdempotencyKey, runIdempotent } from '../../lib/idempotency.js';
import { ROLES } from '../../lib/rbac.js';
import { requirePermission, requireRole } from '../../middleware/auth.js';
import { createPurchaseOrderSchema, listPurchaseOrdersQuerySchema, receivePoLineSchema, updateSourceReceiptSchema, } from './purchase-orders.schemas.js';
import { createPurchaseOrder, deletePurchaseOrderReceipt, getPurchaseOrder, listPurchaseOrders, receivePurchaseOrderLine, updatePurchaseOrderReceipt, updatePurchaseOrderSourceReceipt, } from './purchase-orders.service.js';
const RECEIPT_DIR = path.resolve(process.cwd(), 'uploads/receipts');
if (!fs.existsSync(RECEIPT_DIR)) {
    fs.mkdirSync(RECEIPT_DIR, { recursive: true });
}
const ALLOWED_MIME_TYPES = new Set(['image/jpeg', 'image/png', 'image/webp']);
const ALLOWED_EXTENSIONS = new Set(['.jpg', '.jpeg', '.png', '.webp']);
const receiptStorage = multer.diskStorage({
    destination: (_req, _file, cb) => cb(null, RECEIPT_DIR),
    filename: (_req, file, cb) => {
        const rawExt = path.extname(file.originalname).toLowerCase();
        const ext = ALLOWED_EXTENSIONS.has(rawExt) ? rawExt : '.jpg';
        const unique = `${Date.now()}-${crypto.randomBytes(8).toString('hex')}${ext}`;
        cb(null, unique);
    },
});
const uploadReceipt = multer({
    storage: receiptStorage,
    limits: {
        fileSize: 10 * 1024 * 1024, // 10MB limit
        files: 1,
    },
    fileFilter: (_req, file, cb) => {
        const ext = path.extname(file.originalname).toLowerCase();
        if (!ALLOWED_MIME_TYPES.has(file.mimetype) || !ALLOWED_EXTENSIONS.has(ext)) {
            return cb(new Error('Invalid file type: Only JPEG, PNG, and WebP images are allowed. Executables and scripts are strictly rejected.'));
        }
        cb(null, true);
    },
});
export const purchaseOrdersRouter = Router();
purchaseOrdersRouter.use(requirePermission('ACCESS_PROCUREMENT'));
purchaseOrdersRouter.get('/', async (req, res) => {
    const query = listPurchaseOrdersQuerySchema.parse(req.query);
    res.json(await listPurchaseOrders(query));
});
purchaseOrdersRouter.get('/:id', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    res.json(await getPurchaseOrder(prisma, id));
});
purchaseOrdersRouter.post('/:id/receipt', (req, res, next) => {
    uploadReceipt.single('receipt')(req, res, async (err) => {
        if (err) {
            return next(unprocessable('INVALID_IMAGE', err.message));
        }
        try {
            const { id } = idParamSchema.parse(req.params);
            if (!req.file) {
                throw unprocessable('RECEIPT_REQUIRED', 'Please select an image file to upload.');
            }
            const receiptImageUrl = `/uploads/receipts/${req.file.filename}`;
            const order = await updatePurchaseOrderReceipt(prisma, id, receiptImageUrl);
            res.json(order);
        }
        catch (e) {
            next(e);
        }
    });
});
purchaseOrdersRouter.delete('/:id/receipt', requirePermission('DELETE_RECORDS'), async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const order = await deletePurchaseOrderReceipt(prisma, id);
    res.json(order);
});
purchaseOrdersRouter.patch('/:id/receive-line', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const input = receivePoLineSchema.parse(req.body);
    const order = await withTx(async (tx) => {
        return receivePurchaseOrderLine(tx, id, input.lineId, input.isReceived, input.sourceReceiptNo);
    });
    res.json(order);
});
purchaseOrdersRouter.patch('/:id/source-receipt', async (req, res) => {
    const { id } = idParamSchema.parse(req.params);
    const input = updateSourceReceiptSchema.parse(req.body);
    const order = await updatePurchaseOrderSourceReceipt(prisma, id, input.sourceReceiptNo ?? null);
    res.json(order);
});
purchaseOrdersRouter.post('/', requireIdempotencyKey, async (req, res) => {
    const actor = getActor(req);
    const input = createPurchaseOrderSchema.parse(req.body);
    await runIdempotent(req, res, 'purchase_orders.create', async (tx) => ({
        status: 201,
        body: await createPurchaseOrder(tx, actor, input),
    }));
});
