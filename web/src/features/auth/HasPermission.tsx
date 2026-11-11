import type { ReactNode } from 'react'
import type { UserRole } from './auth.store'
import { useHasRole } from './useHasRole'
import { usePermissions } from './usePermissions'

interface HasPermissionProps {
  roles?: readonly UserRole[]
  permission?: string
  children: ReactNode
  fallback?: ReactNode
}

/** Hides UI the current role or permission cannot use. Never a security boundary: the API re-checks every request. */
export function HasPermission({ roles, permission, children, fallback = null }: HasPermissionProps) {
  const matchesRole = useHasRole(roles ?? [])
  const { hasPermission } = usePermissions()

  if (roles && !matchesRole) {
    return fallback
  }

  if (permission && !hasPermission(permission)) {
    return fallback
  }

  return children
}
