import { ArrowLeft, ShieldAlert } from 'lucide-react'
import { Link } from 'react-router'
import { useAuthStore } from '../features/auth/auth.store'
import { navItemsForUser } from '../layout/navigation'

interface AccessDeniedProps {
  message?: string
}

export function AccessDenied({
  message = 'You do not have permission to access this page. Please contact an administrator to request access.',
}: AccessDeniedProps) {
  const user = useAuthStore((s) => s.user)
  const permitted = navItemsForUser(user)
  const homeTarget = permitted[0]?.to ?? '/'

  return (
    <div className="flex min-h-[60vh] flex-col items-center justify-center p-6 text-center">
      <div className="flex size-16 items-center justify-center rounded-2xl bg-amber-50 text-amber-600 mb-4 border border-amber-200/80 shadow-2xs">
        <ShieldAlert className="size-8" aria-hidden />
      </div>
      <h1 className="text-xl font-bold tracking-tight text-slate-900 mb-2">Access Denied</h1>
      <p className="max-w-md text-sm text-slate-500 mb-6 leading-relaxed">
        {message}
      </p>
      {permitted.length > 0 && (
        <Link
          to={homeTarget}
          className="inline-flex items-center gap-2 rounded-xl bg-emerald-600 px-4 py-2.5 text-xs font-semibold text-white shadow-xs hover:bg-emerald-700 transition"
        >
          <ArrowLeft className="size-4" aria-hidden />
          Return to available pages
        </Link>
      )}
    </div>
  )
}

