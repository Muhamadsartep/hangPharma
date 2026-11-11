import { useAuthStore } from './auth.store'
import type { Permission } from './permissions'

export function usePermissions() {
  const user = useAuthStore((s) => s.user)
  const isSuperAdmin = user?.role === 'Admin'

  const hasPermission = (permission: Permission | string): boolean => {
    if (!user) return false
    if (isSuperAdmin) return true
    return (user.permissions ?? []).includes(permission)
  }

  const hasAnyPermission = (permissions: (Permission | string)[]): boolean => {
    if (!user) return false
    if (isSuperAdmin) return true
    return permissions.some((p) => (user.permissions ?? []).includes(p))
  }

  const hasAllPermissions = (permissions: (Permission | string)[]): boolean => {
    if (!user) return false
    if (isSuperAdmin) return true
    return permissions.every((p) => (user.permissions ?? []).includes(p))
  }

  return {
    user,
    role: user?.role,
    permissions: user?.permissions ?? [],
    isSuperAdmin,
    hasPermission,
    hasAnyPermission,
    hasAllPermissions,
  }
}

