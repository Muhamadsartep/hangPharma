export const AVAILABLE_PERMISSIONS = [
  'ACCESS_PRODUCTS',
  'ACCESS_ORDERS',
  'ACCESS_SUPPLIERS',
  'ACCESS_NOTEBOOK',
  'ACCESS_PROCUREMENT',
  'ACCESS_INVOICES',
  'ACCESS_SPECIAL_ORDERS',
  'VIEW_REPORTS',
  'MANAGE_USERS',
  'DELETE_RECORDS',
] as const;

export type Permission = (typeof AVAILABLE_PERMISSIONS)[number];

export const isValidPermission = (p: string): p is Permission =>
  (AVAILABLE_PERMISSIONS as readonly string[]).includes(p);

