import { Menu, X } from 'lucide-react'
import { useEffect, useId, useRef, useState } from 'react'
import { NavLink, useLocation } from 'react-router'
import { useAuthStore } from '../features/auth/auth.store'
import { cn } from '../lib/cn'
import { BOTTOM_NAV_MAX_ITEMS, navItemsForUser, type NavItem } from './navigation'

const GRID_COLS: Record<number, string> = {
  1: 'grid-cols-1',
  2: 'grid-cols-2',
  3: 'grid-cols-3',
  4: 'grid-cols-4',
  5: 'grid-cols-5',
}

const itemClass = (isActive: boolean) =>
  cn(
    'flex flex-1 flex-col items-center justify-center gap-0.5 text-[10px] font-medium transition-all duration-200',
    'focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-emerald-600',
    isActive ? 'text-emerald-600' : 'text-slate-400 active:text-slate-600',
  )

function NavIcon({ item, isActive }: { item: NavItem; isActive: boolean }) {
  const Icon = item.icon
  return (
    <>
      <span
        className={cn(
          'flex h-8 w-10 items-center justify-center rounded-xl transition-all duration-200',
          isActive ? 'bg-emerald-50 text-emerald-600' : 'text-slate-400',
        )}
      >
        <Icon className="size-[18px]" aria-hidden />
      </span>
      <span className="max-w-full truncate px-1 leading-none">{item.label}</span>
    </>
  )
}

export function BottomNav() {
  const user = useAuthStore((s) => s.user)
  const location = useLocation()
  const [moreOpen, setMoreOpen] = useState(false)
  if (!user) return null

  const all = navItemsForUser(user)
  const overflow = all.length > BOTTOM_NAV_MAX_ITEMS
  const primary = overflow ? all.slice(0, BOTTOM_NAV_MAX_ITEMS - 1) : all
  const extra = overflow ? all.slice(BOTTOM_NAV_MAX_ITEMS - 1) : []
  const extraActive = extra.some((item) => location.pathname.startsWith(item.to))

  return (
    <>
      <nav
        aria-label="Primary"
        className="fixed inset-x-0 bottom-0 z-40 border-t border-slate-200/60 bg-white/80 pb-[env(safe-area-inset-bottom)] backdrop-blur-md md:hidden"
      >
        <ul className={cn('grid', 'pt-1.5 pb-3', GRID_COLS[primary.length + (overflow ? 1 : 0)])}>
          {primary.map((item) => (
            <li key={item.to} className="flex">
              <NavLink to={item.to} end={item.end} className={({ isActive }) => itemClass(isActive)}>
                {({ isActive }) => <NavIcon item={item} isActive={isActive} />}
              </NavLink>
            </li>
          ))}
          {overflow && (
            <li className="flex">
              <button
                type="button"
                aria-haspopup="dialog"
                aria-expanded={moreOpen}
                onClick={() => setMoreOpen(true)}
                className={itemClass(extraActive)}
              >
                <NavIcon item={{ to: '#more', label: 'More', icon: Menu, roles: [] }} isActive={extraActive} />
              </button>
            </li>
          )}
        </ul>
      </nav>
      {overflow && <MoreSheet open={moreOpen} items={extra} onClose={() => setMoreOpen(false)} />}
    </>
  )
}

function MoreSheet({ open, items, onClose }: { open: boolean; items: NavItem[]; onClose: () => void }) {
  const dialogRef = useRef<HTMLDialogElement>(null)
  const titleId = useId()

  useEffect(() => {
    const dialog = dialogRef.current
    if (!dialog) return
    if (open && !dialog.open) dialog.showModal()
    if (!open && dialog.open) dialog.close()
  }, [open])

  return (
    <dialog
      ref={dialogRef}
      aria-labelledby={titleId}
      onClose={onClose}
      onClick={(e) => {
        if (e.target === e.currentTarget) onClose()
      }}
      className="m-0 mt-auto w-full max-w-full rounded-t-2xl bg-white p-0 text-slate-900 backdrop:bg-slate-900/50 md:hidden overflow-hidden"
    >
      <div className="flex items-center justify-between border-b border-slate-200 px-4 py-3">
        <h2 id={titleId} className="text-base font-semibold">
          More
        </h2>
        <button
          type="button"
          onClick={onClose}
          aria-label="Close"
          className="inline-flex size-10 items-center justify-center rounded-lg text-slate-500 hover:bg-slate-100"
        >
          <X className="size-5" aria-hidden />
        </button>
      </div>
      <ul className="p-2 pb-[max(0.5rem,env(safe-area-inset-bottom))]">
        {items.map(({ to, label, icon: Icon, end }) => (
          <li key={to}>
            <NavLink
              to={to}
              end={end}
              onClick={onClose}
              className={({ isActive }) =>
                cn(
                  'flex h-12 items-center gap-3 rounded-lg px-3 text-sm font-medium',
                  isActive ? 'bg-emerald-50 text-emerald-700' : 'text-slate-700 hover:bg-slate-100',
                )
              }
            >
              <Icon className="size-5" aria-hidden />
              {label}
            </NavLink>
          </li>
        ))}
      </ul>
    </dialog>
  )
}
