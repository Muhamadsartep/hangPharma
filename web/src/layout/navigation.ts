import {
  BarChart3,
  ClipboardList,
  Compass,
  NotebookPen,
  Pill,
  Truck,
  Warehouse,
  Users,
  Database,
  type LucideIcon,
} from 'lucide-react'
import type { UserRole } from '../features/auth/auth.store'
import { ALL_ROLES } from '../features/auth/permissions'

export interface NavItem {
  to: string
  label: string
  icon: LucideIcon
  roles: readonly UserRole[]
  permission?: string
  end?: boolean
}

/** UI visibility only. The API enforces RBAC independently. Order = mobile priority. */
export const NAV_ITEMS: readonly NavItem[] = [
  { to: '/', label: 'Notebook', icon: NotebookPen, roles: ALL_ROLES, permission: 'ACCESS_NOTEBOOK', end: true },
  { to: '/order-sheets', label: 'Orders', icon: ClipboardList, roles: ALL_ROLES, permission: 'ACCESS_ORDERS' },
  { to: '/procurement', label: 'Procurement', icon: Truck, roles: ALL_ROLES, permission: 'ACCESS_PROCUREMENT' },
  { to: '/suppliers', label: 'Suppliers', icon: Warehouse, roles: ALL_ROLES, permission: 'ACCESS_SUPPLIERS' },
  { to: '/special-orders', label: 'Rare Items', icon: Compass, roles: ALL_ROLES, permission: 'ACCESS_SPECIAL_ORDERS' },
  { to: '/products', label: 'Products', icon: Pill, roles: ALL_ROLES, permission: 'ACCESS_PRODUCTS' },
  { to: '/reports', label: 'Reports', icon: BarChart3, roles: ALL_ROLES, permission: 'VIEW_REPORTS' },
  { to: '/users', label: 'Users', icon: Users, roles: ALL_ROLES, permission: 'MANAGE_USERS' },
  { to: '/backups', label: 'Backups', icon: Database, roles: ['Admin'], end: true },
]

/** Bottom navigation stops being usable past 5 targets on a 320px viewport. */
export const BOTTOM_NAV_MAX_ITEMS = 5

export const isNavItemVisible = (
  item: NavItem,
  user: { role: UserRole; permissions?: string[] } | null,
): boolean => {
  if (!user) return false
  if (!item.roles.includes(user.role)) return false
  if (item.permission) {
    if (user.role === 'Admin') return true
    return (user.permissions ?? []).includes(item.permission)
  }
  return true
}

export const navItemsForUser = (
  user: { role: UserRole; permissions?: string[] } | null,
): NavItem[] => {
  if (!user) return []
  return NAV_ITEMS.filter((item) => isNavItemVisible(item, user))
}

export const navItemsFor = (role: UserRole): NavItem[] => NAV_ITEMS.filter((item) => item.roles.includes(role))
