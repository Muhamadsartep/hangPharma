import { z } from 'zod';
import { versionSchema } from '../../lib/http.js';

/** Trims and collapses inner whitespace so "Al  Noor " and "Al Noor" are the same supplier. */
export const normalizeText = (raw: string): string => raw.trim().replace(/\s+/g, ' ');

export const supplierNameSchema = z.string().transform(normalizeText).pipe(z.string().min(1).max(255));

const optionalText = (max: number) =>
  z
    .string()
    .transform(normalizeText)
    .pipe(z.string().max(max))
    .transform((v) => (v.length === 0 ? null : v));

export const contactInfoSchema = optionalText(255);
export const addressSchema = optionalText(500);

export const createSupplierSchema = z.strictObject({
  name: supplierNameSchema,
  contactInfo: contactInfoSchema.optional(),
  address: addressSchema.optional(),
});

export const updateSupplierSchema = z
  .strictObject({
    version: versionSchema,
    name: supplierNameSchema.optional(),
    contactInfo: contactInfoSchema.nullable().optional(),
    address: addressSchema.nullable().optional(),
  })
  .refine((v) => v.name !== undefined || v.contactInfo !== undefined || v.address !== undefined, {
    message: 'Nothing to update',
  });

export const deleteSupplierQuerySchema = z.object({
  version: z.coerce.number().int().positive(),
});

export const listSuppliersQuerySchema = z.object({
  q: z.string().trim().min(1).max(100).optional(),
  limit: z.coerce.number().int().min(1).max(100).default(25),
  cursor: z.string().max(512).optional(),
});

export type CreateSupplierInput = z.infer<typeof createSupplierSchema>;
export type UpdateSupplierInput = z.infer<typeof updateSupplierSchema>;
export type ListSuppliersQuery = z.infer<typeof listSuppliersQuerySchema>;

export interface SupplierImportRow {
  name: string;
  contactInfo: string | null;
  address: string | null;
}
