import { lazy, Suspense } from 'react'
import { Navigate } from 'react-router'
import { AccessDenied } from '../components/AccessDenied'
import { useAuthStore } from '../features/auth/auth.store'
import { usePermissions } from '../features/auth/usePermissions'
import { navItemsForUser } from '../layout/navigation'

const NotebookPage = lazy(() => import('./NotebookPage'))

export default function IndexRoute() {
  const user = useAuthStore((s) => s.user)
  const { hasPermission } = usePermissions()

  if (hasPermission('ACCESS_NOTEBOOK')) {
    return (
      <Suspense fallback={null}>
        <NotebookPage />
      </Suspense>
    )
  }

  const permitted = navItemsForUser(user)
  const firstAllowed = permitted.find((item) => item.to !== '/')
  if (firstAllowed) {
    return <Navigate to={firstAllowed.to} replace />
  }

  return (
    <AccessDenied message="No accessible modules are currently assigned to your account. Please contact an administrator." />
  )
}

