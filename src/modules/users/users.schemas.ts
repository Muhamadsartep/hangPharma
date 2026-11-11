import { z } from 'zod';
import { USER_ROLES } from '../../db/types.js';
import { versionSchema } from '../../lib/http.js';
import { paginationQuerySchema } from '../../lib/pagination.js';

const emailSchema = z
  .string()
  .trim()
  .email()
  .max(254)
  .transform((e) => e.toLowerCase());

export const passwordSchema = z.string().min(12, 'Password must be at least 12 characters').max(128);

const roleSchema = z.enum(USER_ROLES);

const permissionItemSchema = z.string().trim().min(1).max(64);

export const createUserSchema = z.strictObject({
  email: emailSchema,
  password: passwordSchema,
  role: roleSchema,
  permissions: z.array(permissionItemSchema).max(100).default([]),
});

export const updateUserSchema = z
  .strictObject({
    version: versionSchema,
    email: emailSchema.optional(),
    role: roleSchema.optional(),
    password: passwordSchema.optional(),
    permissions: z.array(permissionItemSchema).max(100).optional(),
  })
  .refine(
    (v) =>
      v.email !== undefined ||
      v.role !== undefined ||
      v.password !== undefined ||
      v.permissions !== undefined,
    {
      message: 'Nothing to update',
    },
  );

export const deleteUserQuerySchema = z.object({
  version: z.coerce.number().int().positive(),
});

export const updatePermissionsSchema = z.strictObject({
  version: versionSchema,
  permissions: z.array(permissionItemSchema).max(100),
});

export const listUsersQuerySchema = paginationQuerySchema.extend({
  q: z.string().trim().min(1).max(254).optional(),
  role: roleSchema.optional(),
});

export type CreateUserInput = z.infer<typeof createUserSchema>;
export type UpdateUserInput = z.infer<typeof updateUserSchema>;
export type UpdatePermissionsInput = z.infer<typeof updatePermissionsSchema>;
export type ListUsersQuery = z.infer<typeof listUsersQuerySchema>;
