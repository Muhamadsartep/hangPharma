import { Menu, X } from 'lucide-react'
import { useEffect, useId, useMemo, useState } from 'react'
import { NavLink, useLocation } from 'react-router'
import { useAuthStore } from '../features/auth/auth.store'
import { cn } from '../lib/cn'
import { BOTTOM_NAV_MAX_ITEMS, navItemsForUser, type NavItem } from './navigation'

const isItemActive = (item: NavItem, pathname: string) => {
  if (item.end) return pathname === item.to
  return item.to === '/' ? pathname === '/' : pathname.startsWith(item.to)
}

export function BottomNav() {
  const user = useAuthStore((s) => s.user)
  const location = useLocation()
  const [moreOpen, setMoreOpen] = useState(false)

  const all = useMemo(() => (user ? navItemsForUser(user) : []), [user])
  const overflow = all.length > BOTTOM_NAV_MAX_ITEMS
  const primary = useMemo(
    () => (overflow ? all.slice(0, BOTTOM_NAV_MAX_ITEMS - 1) : all),
    [all, overflow],
  )
  const extra = useMemo(
    () => (overflow ? all.slice(BOTTOM_NAV_MAX_ITEMS - 1) : []),
    [all, overflow],
  )

  const extraActive = useMemo(
    () => extra.some((item) => isItemActive(item, location.pathname)),
    [extra, location.pathname],
  )

  // Determine active item index for the animated sliding indicator
  const activeIndex = useMemo(() => {
    const idx = primary.findIndex((item) => isItemActive(item, location.pathname))
    if (idx !== -1) return idx
    if (extraActive) return primary.length // More button index
    return -1
  }, [primary, extraActive, location.pathname])

  if (!user || all.length === 0) return null

  const totalCount = primary.length + (overflow ? 1 : 0)

  return (
    <>
      {/* Floating Container */}
      <div className="fixed bottom-3.5 inset-x-0 z-40 flex justify-center px-4 pointer-events-none md:hidden pb-[env(safe-area-inset-bottom)]">
        <nav
          aria-label="Primary Mobile Navigation"
          className="pointer-events-auto relative w-full max-w-sm sm:max-w-md h-16 rounded-full bg-white/85 backdrop-blur-xl backdrop-saturate-150 border border-white/70 shadow-[0_12px_36px_-6px_rgba(15,23,42,0.16)] ring-1 ring-slate-900/5 p-1.5 flex items-center"
        >
          {/* Animated Sliding Pill Background Indicator */}
          {activeIndex >= 0 && (
            <div
              className="absolute top-1.5 bottom-1.5 left-0 transition-transform duration-300 ease-[cubic-bezier(0.34,1.4,0.64,1)] pointer-events-none p-0.5"
              style={{
                width: `${100 / totalCount}%`,
                transform: `translateX(${activeIndex * 100}%)`,
              }}
            >
              <div className="w-full h-full rounded-full bg-gradient-to-r from-emerald-600 to-teal-500 shadow-md shadow-emerald-600/30" />
            </div>
          )}

          {/* Nav Items List */}
          <div className="relative flex items-center justify-between w-full h-full">
            {primary.map((item) => {
              const Icon = item.icon
              return (
                <NavLink
                  key={item.to}
                  to={item.to}
                  end={item.end}
                  className={({ isActive }) =>
                    cn(
                      'relative z-10 flex-1 h-full flex flex-col items-center justify-center text-center focus-visible:outline-none transition-all duration-200 select-none group',
                      isActive ? 'text-white' : 'text-slate-400 hover:text-slate-600 active:scale-95',
                    )
                  }
                >
                  {({ isActive }) => (
                    <>
                      <Icon
                        className={cn(
                          'size-5 transition-transform duration-200',
                          isActive && 'scale-105 -translate-y-0.5',
                        )}
                        aria-hidden="true"
                      />
                      {isActive ? (
                        <span className="text-[10px] font-semibold tracking-tight leading-none truncate max-w-[56px] animate-in fade-in zoom-in-95 duration-200">
                          {item.label}
                        </span>
                      ) : (
                        <span className="sr-only">{item.label}</span>
                      )}
                    </>
                  )}
                </NavLink>
              )
            })}

            {/* Overflow "More" Button */}
            {overflow && (
              <button
                type="button"
                aria-haspopup="dialog"
                aria-expanded={moreOpen}
                onClick={() => setMoreOpen(true)}
                className={cn(
                  'relative z-10 flex-1 h-full flex flex-col items-center justify-center text-center focus-visible:outline-none transition-all duration-200 select-none group',
                  extraActive ? 'text-white' : 'text-slate-400 hover:text-slate-600 active:scale-95',
                )}
              >
                <Menu
                  className={cn(
                    'size-5 transition-transform duration-200',
                    extraActive && 'scale-105 -translate-y-0.5',
                  )}
                  aria-hidden="true"
                />
                {extraActive ? (
                  <span className="text-[10px] font-semibold tracking-tight leading-none truncate max-w-[56px] animate-in fade-in zoom-in-95 duration-200">
                    More
                  </span>
                ) : (
                  <span className="sr-only">More</span>
                )}
              </button>
            )}
          </div>
        </nav>
      </div>

      {/* Overflow More Drawer Sheet */}
      {overflow && <MoreSheet open={moreOpen} items={extra} onClose={() => setMoreOpen(false)} />}
    </>
  )
}

function MoreSheet({ open, items, onClose }: { open: boolean; items: NavItem[]; onClose: () => void }) {
  const location = useLocation()
  const titleId = useId()

  useEffect(() => {
    if (!open) return
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') onClose()
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [open, onClose])

  if (!open) return null

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-labelledby={titleId}
      className="fixed inset-0 z-50 flex flex-col justify-end p-3 sm:p-4 bg-slate-900/60 backdrop-blur-sm transition-opacity animate-in fade-in duration-200 md:hidden"
      onClick={(e) => {
        if (e.target === e.currentTarget) onClose()
      }}
    >
      <div
        className="w-full max-w-sm sm:max-w-md mx-auto bg-white/95 backdrop-blur-xl rounded-3xl shadow-2xl border border-white/70 overflow-hidden transform transition-all animate-in slide-in-from-bottom duration-200 pb-[max(0.75rem,env(safe-area-inset-bottom))]"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-center justify-between border-b border-slate-100 px-5 py-4">
          <div className="flex items-center gap-2">
            <span className="size-2 rounded-full bg-emerald-500 animate-pulse" />
            <h2 id={titleId} className="text-base font-semibold text-slate-900">
              More Navigation
            </h2>
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label="Close"
            className="size-8 rounded-full bg-slate-100 hover:bg-slate-200 text-slate-500 hover:text-slate-700 flex items-center justify-center transition-colors"
          >
            <X className="size-4" aria-hidden="true" />
          </button>
        </div>
        <ul className="p-3 space-y-1">
          {items.map(({ to, label, icon: Icon, end }) => {
            const isActive = isItemActive({ to, end } as NavItem, location.pathname)
            return (
              <li key={to}>
                <NavLink
                  to={to}
                  end={end}
                  onClick={onClose}
                  className={cn(
                    'flex h-12 items-center gap-3.5 rounded-2xl px-4 text-sm font-medium transition-colors',
                    isActive
                      ? 'bg-emerald-50 text-emerald-700 font-semibold shadow-sm'
                      : 'text-slate-700 hover:bg-slate-100/70',
                  )}
                >
                  <span
                    className={cn(
                      'size-8 rounded-xl flex items-center justify-center',
                      isActive ? 'bg-emerald-600 text-white' : 'bg-slate-100 text-slate-500',
                    )}
                  >
                    <Icon className="size-4" aria-hidden="true" />
                  </span>
                  <span>{label}</span>
                </NavLink>
              </li>
            )
          })}
        </ul>
      </div>
    </div>
  )
}
