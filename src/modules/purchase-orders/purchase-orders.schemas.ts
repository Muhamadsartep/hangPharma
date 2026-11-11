import { z } from 'zod';
import { paginationQuerySchema } from '../../lib/pagination.js';

export const MAX_PO_REQUESTS = 500;

export const createPurchaseOrderSchema = z.strictObject({
  supplierId: z.uuid(),
  requestIds: z
    .array(z.uuid())
    .min(1)
    .max(MAX_PO_REQUESTS)
    .refine((ids) => new Set(ids).size === ids.length, { message: 'Duplicate requestIds' }),
  notes: z
    .string()
    .trim()
    .max(2000)
    .optional()
    .transform((v) => (v === undefined || v.length === 0 ? undefined : v)),
});

export const listPurchaseOrdersQuerySchema = paginationQuerySchema.extend({
  from: z.string().trim().max(50).optional(),
  to: z.string().trim().max(50).optional(),
  tab: z.enum(['PENDING', 'COMPLETED']).optional(),
  status: z.enum(['PENDING', 'PARTIAL', 'COMPLETED']).optional(),
});

export const receivePoLineSchema = z.strictObject({
  lineId: z.uuid(),
  isReceived: z.boolean(),
  sourceReceiptNo: z.string().trim().max(100).optional().nullable(),
});

export const updateSourceReceiptSchema = z.strictObject({
  sourceReceiptNo: z.string().trim().max(100).optional().nullable(),
});

export type CreatePurchaseOrderInput = z.infer<typeof createPurchaseOrderSchema>;
export type ListPurchaseOrdersQuery = z.infer<typeof listPurchaseOrdersQuerySchema>;
export type ReceivePoLineInput = z.infer<typeof receivePoLineSchema>;
export type UpdateSourceReceiptInput = z.infer<typeof updateSourceReceiptSchema>;
