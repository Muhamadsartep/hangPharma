import { z } from 'zod';
import { paginationQuerySchema } from '../../lib/pagination.js';

export const MAX_SHEETS_PER_INVOICE = 500;

export const generateInvoiceSchema = z.discriminatedUnion('mode', [
  z.strictObject({
    mode: z.literal('selected'),
    orderSheetIds: z
      .array(z.uuid())
      .min(1)
      .max(MAX_SHEETS_PER_INVOICE)
      .refine((ids) => new Set(ids).size === ids.length, { message: 'Duplicate orderSheetIds' }),
  }),
  z.strictObject({
    mode: z.literal('all_pending'),
    limit: z.number().int().min(1).max(MAX_SHEETS_PER_INVOICE).default(MAX_SHEETS_PER_INVOICE),
  }),
]);

export const listInvoicesQuerySchema = paginationQuerySchema;

export type GenerateInvoiceInput = z.infer<typeof generateInvoiceSchema>;
export type ListInvoicesQuery = z.infer<typeof listInvoicesQuerySchema>;
