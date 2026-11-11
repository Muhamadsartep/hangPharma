import { z } from 'zod';
import { decimal15Schema, versionSchema } from '../../lib/http.js';
import { paginationQuerySchema } from '../../lib/pagination.js';

export const barcodeSchema = z
  .string()
  .trim()
  .transform((s) => s.replace(/\s+/g, ''))
  .pipe(
    z
      .string()
      .max(64)
      .regex(/^[A-Za-z0-9._-]+$/, 'Barcode may contain only letters, digits, dot, underscore, hyphen'),
  );

export const productNameSchema = z.string().trim().min(1, 'Item name is required').max(255);

export const catalogRowSchema = z.strictObject({
  itemName: productNameSchema,
  barcode: z.string().trim().max(64).optional().nullable(),
  tradeName: z.string().trim().max(255).optional().nullable(),
  bonus: z.string().trim().max(64).optional().nullable(),
  stock: decimal15Schema.optional().default('0'),
});

export const createProductSchema = z.strictObject({
  itemName: productNameSchema,
  stock: decimal15Schema.default('0'),
  tradeName: z.string().trim().max(255).optional().nullable(),
  barcode: z.string().trim().max(64).optional().nullable(),
  bonus: z.string().trim().max(64).optional().nullable(),
});

export const updateProductSchema = z
  .strictObject({
    version: versionSchema.optional(),
    itemName: productNameSchema.optional(),
    stock: decimal15Schema.optional(),
    tradeName: z.string().trim().max(255).optional().nullable(),
    barcode: z.string().trim().max(64).optional().nullable(),
    bonus: z.string().trim().max(64).optional().nullable(),
  })
  .refine(
    (v) =>
      v.itemName !== undefined ||
      v.stock !== undefined ||
      v.tradeName !== undefined ||
      v.barcode !== undefined ||
      v.bonus !== undefined,
    { message: 'At least one field must be updated' },
  );

const searchTerm = z.string().trim().min(1).max(100);

export const listProductsQuerySchema = paginationQuerySchema.extend({
  page: z.coerce.number().int().min(1).default(1),
  q: searchTerm.optional(),
  itemName: searchTerm.optional(),
  tradeName: searchTerm.optional(),
  barcode: z.string().trim().max(64).optional(),
});

export type CatalogRow = z.infer<typeof catalogRowSchema>;
export type CreateProductInput = z.infer<typeof createProductSchema>;
export type UpdateProductInput = z.infer<typeof updateProductSchema>;
export type ListProductsQuery = z.infer<typeof listProductsQuerySchema>;
