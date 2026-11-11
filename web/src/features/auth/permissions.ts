import { USER_ROLES, type UserRole } from './auth.store'

/** UI visibility only; mirrors `src/lib/rbac.ts`. The API enforces RBAC independently on every request. */
export const ALL_ROLES: readonly UserRole[] = USER_ROLES
export const MANAGER_ROLES: readonly UserRole[] = ['Admin', 'Pharmacist']
export const ADMIN_ROLES: readonly UserRole[] = ['Admin']

export const AVAILABLE_PERMISSIONS = [
  'ACCESS_PRODUCTS',
  'ACCESS_ORDERS',
  'ACCESS_SUPPLIERS',
  'ACCESS_NOTEBOOK',
  'ACCESS_PROCUREMENT',
  'ACCESS_SPECIAL_ORDERS',
  'VIEW_REPORTS',
  'ACCESS_INVOICES',
  'MANAGE_USERS',
  'DELETE_RECORDS',
] as const

export type Permission = (typeof AVAILABLE_PERMISSIONS)[number]

export interface PermissionDetail {
  label: string
  description: string
  category: 'Page Access' | 'Action Privileges'
}

export const PERMISSION_DETAILS: Record<Permission, PermissionDetail> = {
  ACCESS_PRODUCTS: {
    label: 'Products Access',
    description: 'Browse medicine catalog, search barcodes, and view stock',
    category: 'Page Access',
  },
  ACCESS_ORDERS: {
    label: 'Orders Access',
    description: 'Create, edit, and submit customer order sheets',
    category: 'Page Access',
  },
  ACCESS_SUPPLIERS: {
    label: 'Suppliers Access',
    description: 'View supplier directories and manage vendor details',
    category: 'Page Access',
  },
  ACCESS_NOTEBOOK: {
    label: 'Notebook Access',
    description: 'View, add, and manage daily tasks and checklist notes',
    category: 'Page Access',
  },
  ACCESS_PROCUREMENT: {
    label: 'Procurement Access',
    description: 'Access shortage procurement and purchase orders',
    category: 'Page Access',
  },
  ACCESS_SPECIAL_ORDERS: {
    label: 'Rare Items Access',
    description: 'View and track hard-to-find materials and sourcing',
    category: 'Page Access',
  },
  VIEW_REPORTS: {
    label: 'Reports & Analytics',
    description: 'Access analytics, statistics, and business intelligence reports',
    category: 'Page Access',
  },
  ACCESS_INVOICES: {
    label: 'Invoices Access',
    description: 'Generate and review sales invoices and sequences',
    category: 'Page Access',
  },
  MANAGE_USERS: {
    label: 'Manage Users',
    description: 'Create and configure employee staff accounts and permissions',
    category: 'Action Privileges',
  },
  DELETE_RECORDS: {
    label: 'Delete Records',
    description: 'Allow deleting products, orders, notes, and records',
    category: 'Action Privileges',
  },
}

export const hasRole = (role: UserRole | undefined, allowed: readonly UserRole[]): boolean =>
  role !== undefined && allowed.includes(role)
