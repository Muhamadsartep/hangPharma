import { Loader2, WifiOff } from 'lucide-react'
import type { ReactNode } from 'react'
import { Navigate, Outlet, useLocation } from 'react-router'
import { AccessDenied } from '../../components/AccessDenied'
import { useAuthStore, type UserRole } from './auth.store'
import { usePermissions } from './usePermissions'

interface RequireAuthProps {
  roles?: readonly UserRole[]
  permission?: string
}

function FullScreenStatus({ children }: { children: ReactNode }) {
  return (
    <div role="status" className="flex min-h-dvh flex-col items-center justify-center gap-3 px-6 text-center text-slate-600">
      {children}
    </div>
  )
}

/** UX guard only; never a security boundary. The API re-verifies JWT and role on every request. */
export function RequireAuth({ roles, permission }: RequireAuthProps) {
  const status = useAuthStore((s) => s.status)
  const role = useAuthStore((s) => s.user?.role)
  const { hasPermission } = usePermissions()
  const location = useLocation()

  if (status === 'initializing') {
    return (
      <FullScreenStatus>
        <Loader2 className="size-8 animate-spin text-emerald-600" aria-hidden />
        <span className="text-sm">Restoring session…</span>
      </FullScreenStatus>
    )
  }

  if (status === 'offline') {
    return (
      <FullScreenStatus>
        <WifiOff className="size-8 text-slate-400" aria-hidden />
        <p className="text-base font-medium text-slate-900">You are offline</p>
        <p className="max-w-xs text-sm">Your session will be restored automatically when the connection returns.</p>
      </FullScreenStatus>
    )
  }

  if (status !== 'authenticated' || !role) {
    return <Navigate to="/login" replace state={{ from: location.pathname + location.search }} />
  }
  if (roles && !roles.includes(role)) {
    return <AccessDenied message="Your user role does not have access to this section." />
  }
  if (permission && !hasPermission(permission)) {
    return <AccessDenied message="You do not have permission to access this page. Please contact an administrator." />
  }
  return <Outlet />
}
