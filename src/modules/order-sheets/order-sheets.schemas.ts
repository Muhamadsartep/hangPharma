import { z } from 'zod';
import { ORDER_SHEET_STATUSES } from '../../db/types.js';
import { positiveDecimal15Schema, versionSchema } from '../../lib/http.js';
import { paginationQuerySchema } from '../../lib/pagination.js';

const notes = z.string().trim().max(2000);

export const createOrderSheetSchema = z.strictObject({
  productId: z.uuid(),
  quantity: positiveDecimal15Schema,
  notes: notes.optional(),
  bonus: z.string().trim().max(64).optional(),
});

export const MAX_BATCH_ITEMS = 200;

export const createOrderSheetBatchSchema = z.strictObject({
  items: z
    .array(createOrderSheetSchema)
    .min(1)
    .max(MAX_BATCH_ITEMS)
    .refine((items) => new Set(items.map((i) => i.productId)).size === items.length, {
      message: 'Duplicate productId in batch; merge quantities client-side',
    }),
});

export const updateOrderSheetSchema = z
  .strictObject({
    version: versionSchema,
    quantity: positiveDecimal15Schema.optional(),
    notes: notes.nullable().optional(),
  })
  .refine((v) => v.quantity !== undefined || v.notes !== undefined, { message: 'Nothing to update' });

export const deleteOrderSheetQuerySchema = z.object({
  version: z.coerce.number().int().positive(),
});

export const listOrderSheetsQuerySchema = paginationQuerySchema.extend({
  status: z.enum(ORDER_SHEET_STATUSES).optional(),
  createdBy: z.uuid().optional(),
});

export const moveToShortageSchema = z.strictObject({
  version: versionSchema,
});

export type CreateOrderSheetInput = z.infer<typeof createOrderSheetSchema>;
export type MoveToShortageInput = z.infer<typeof moveToShortageSchema>;
export type CreateOrderSheetBatchInput = z.infer<typeof createOrderSheetBatchSchema>;
export type UpdateOrderSheetInput = z.infer<typeof updateOrderSheetSchema>;
export type ListOrderSheetsQuery = z.infer<typeof listOrderSheetsQuerySchema>;
