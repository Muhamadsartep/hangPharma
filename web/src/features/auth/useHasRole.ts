import { useAuthStore, type UserRole } from './auth.store'
import { hasRole } from './permissions'

export function useHasRole(allowed: readonly UserRole[]): boolean {
  const role = useAuthStore((s) => s.user?.role)
  return hasRole(role, allowed)
}
