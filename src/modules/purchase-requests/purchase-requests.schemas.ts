import { z } from 'zod';
import { PURCHASE_REQUEST_STATUSES } from '../../db/types.js';
import { positiveDecimal15Schema } from '../../lib/http.js';
import { paginationQuerySchema } from '../../lib/pagination.js';

export const createPurchaseRequestSchema = z.strictObject({
  productId: z.uuid(),
  quantity: positiveDecimal15Schema,
  notes: z
    .string()
    .trim()
    .max(2000)
    .optional()
    .transform((v) => (v === undefined || v.length === 0 ? undefined : v)),
});

export const listPurchaseRequestsQuerySchema = paginationQuerySchema.extend({
  status: z.enum(PURCHASE_REQUEST_STATUSES).optional(),
  mine: z
    .enum(['true', 'false'])
    .optional()
    .transform((v) => v === 'true'),
  from: z.string().trim().max(50).optional(),
  to: z.string().trim().max(50).optional(),
});

export const cancelPurchaseRequestQuerySchema = z.object({
  version: z.coerce.number().int().positive(),
});

export type CreatePurchaseRequestInput = z.infer<typeof createPurchaseRequestSchema>;
export type ListPurchaseRequestsQuery = z.infer<typeof listPurchaseRequestsQuerySchema>;
