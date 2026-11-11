import type { UserRole } from '../db/types.js';

/** "Manager" in product requirements maps to Admin + Pharmacist; there is no separate Manager role. */
export const ROLES = {
  ALL: ['Admin', 'Pharmacist', 'DataEntry'],
  MANAGERS: ['Admin', 'Pharmacist'],
  ADMIN: ['Admin'],
} as const satisfies Record<string, readonly UserRole[]>;
