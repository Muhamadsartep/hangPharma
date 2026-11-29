import { z } from 'zod';
import { SPECIAL_ORDER_STATUSES } from '../../db/types.js';

export const specialOrderStatusSchema = z.enum(SPECIAL_ORDER_STATUSES);

export const createSpecialOrderSchema = z.strictObject({
  itemName: z.string().trim().min(1, 'Item name is required').max(255),
  notes: z
    .string()
    .trim()
    .max(4000)
    .optional()
    .nullable()
    .transform((v) => (v === undefined || v === '' ? null : v)),
  status: specialOrderStatusSchema.optional().default('PENDING'),
});

export const updateSpecialOrderStatusSchema = z.strictObject({
  status: specialOrderStatusSchema,
});

export const updateSpecialOrderSchema = z.strictObject({
  itemName: z.string().trim().min(1).max(255).optional(),
  notes: z
    .string()
    .trim()
    .max(4000)
    .optional()
    .nullable()
    .transform((v) => (v === undefined || v === '' ? null : v)),
  status: specialOrderStatusSchema.optional(),
});

export const listSpecialOrdersQuerySchema = z.strictObject({
  status: specialOrderStatusSchema.optional(),
  q: z
    .string()
    .trim()
    .max(255)
    .optional()
    .transform((v) => (v && v.length > 0 ? v : undefined)),
});

export type CreateSpecialOrderInput = z.infer<typeof createSpecialOrderSchema>;
export type UpdateSpecialOrderStatusInput = z.infer<typeof updateSpecialOrderStatusSchema>;
export type UpdateSpecialOrderInput = z.infer<typeof updateSpecialOrderSchema>;
export type ListSpecialOrdersQuery = z.infer<typeof listSpecialOrdersQuerySchema>;
