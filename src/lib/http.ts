import type { Request } from 'express';
import { z } from 'zod';
import { USER_ROLES, type UserRole } from '../db/types.js';
import { unauthorized } from './errors.js';
import { ROLES } from './rbac.js';

export interface Actor {
  id: string;
  role: UserRole;
  permissions: string[];
}

const actorSchema = z.object({
  id: z.uuid(),
  role: z.enum(USER_ROLES),
  permissions: z.array(z.string()).default([]),
});

export function getActor(req: Request): Actor {
  const parsed = actorSchema.safeParse(req.user);
  if (!parsed.success) throw unauthorized();
  return parsed.data;
}

export const isPrivileged = (actor: Actor): boolean => (ROLES.MANAGERS as readonly UserRole[]).includes(actor.role);

export const idParamSchema = z.object({ id: z.uuid() });

/** Exact decimal string fitting numeric(15,2). Never accept JSON numbers for money. */
export const decimal15Schema = z
  .string()
  .regex(/^(0|[1-9]\d{0,12})(\.\d{1,2})?$/, 'Must be a decimal string with max 13 integer digits and 2 decimals');

export const positiveDecimal15Schema = decimal15Schema.refine((v) => /[1-9]/.test(v), 'Must be greater than zero');

export const versionSchema = z.number().int().positive();
