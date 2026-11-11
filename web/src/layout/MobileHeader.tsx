import { LogOut } from 'lucide-react'
import { useAuthStore } from '../features/auth/auth.store'

export function MobileHeader() {
  const user = useAuthStore((s) => s.user)
  const logout = useAuthStore((s) => s.logout)
  if (!user) return null

  return (
    <header className="sticky top-0 z-30 border-b border-slate-200/60 bg-white/80 pt-[env(safe-area-inset-top)] backdrop-blur-md md:hidden">
      <div className="flex h-14 items-center justify-between gap-3 px-4">
        <div className="flex items-center gap-2.5 min-w-0">
          <img src="/logo.png" alt="Hang Pharma Logo" className="h-7 w-auto shrink-0 object-contain" />
          <div className="min-w-0">
            <p className="truncate text-sm font-semibold tracking-tight text-slate-900 leading-tight">Hang Pharma</p>
            <span className="inline-block rounded-full bg-emerald-50 px-2 py-px text-[10px] font-medium text-emerald-700 leading-none mt-0.5">
              {user.role}
            </span>
          </div>
        </div>
        <button
          type="button"
          onClick={logout}
          aria-label="Log out"
          className="inline-flex size-9 items-center justify-center rounded-full text-slate-400 hover:bg-slate-100 hover:text-red-500 transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-red-600"
        >
          <LogOut className="size-[17px] rtl:-scale-x-100" aria-hidden />
        </button>
      </div>
    </header>
  )
}
