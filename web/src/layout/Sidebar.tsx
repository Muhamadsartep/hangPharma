import { LogOut, PanelLeftClose, PanelLeftOpen } from 'lucide-react'
import { NavLink } from 'react-router'
import { useAuthStore } from '../features/auth/auth.store'
import { cn } from '../lib/cn'
import { HasPermission } from '../features/auth/HasPermission'
import { NAV_ITEMS } from './navigation'
import { useUiStore } from './ui.store'

export function Sidebar() {
  const user = useAuthStore((s) => s.user)
  const logout = useAuthStore((s) => s.logout)
  const collapsed = useUiStore((s) => s.sidebarCollapsed)
  const toggleSidebar = useUiStore((s) => s.toggleSidebar)

  if (!user) return null

  return (
    <aside
      className={cn(
        'sticky top-0 hidden h-dvh shrink-0 flex-col border-e border-slate-200 bg-white md:flex',
        'transition-[width] duration-200 ease-out motion-reduce:transition-none',
        collapsed ? 'w-18' : 'w-64',
      )}
    >
      <div className={cn('flex h-16 items-center border-b border-slate-200 px-3', collapsed ? 'justify-center' : 'justify-between')}>
        {!collapsed && (
          <div className="flex items-center min-w-0 ps-1">
            <img src="/logo.png" alt="Hang Pharma Logo" className="h-8 w-auto mr-2 shrink-0 object-contain" />
            <span className="truncate text-lg font-semibold tracking-tight text-slate-900">Hang Pharma</span>
          </div>
        )}
        <button
          type="button"
          onClick={toggleSidebar}
          aria-expanded={!collapsed}
          aria-controls="sidebar-nav"
          aria-label={collapsed ? 'Expand sidebar' : 'Collapse sidebar'}
          className="inline-flex size-10 items-center justify-center rounded-lg text-slate-500 hover:bg-slate-100 hover:text-slate-900 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-emerald-600"
        >
          {collapsed ? (
            <PanelLeftOpen className="size-5 rtl:-scale-x-100" aria-hidden />
          ) : (
            <PanelLeftClose className="size-5 rtl:-scale-x-100" aria-hidden />
          )}
        </button>
      </div>

      <nav id="sidebar-nav" aria-label="Primary" className="flex-1 overflow-y-auto p-2">
        <ul className="flex flex-col gap-1">
          {NAV_ITEMS.map(({ to, label, icon: Icon, end, roles, permission }) => (
            <HasPermission key={to} roles={roles} permission={permission}>
              <li>
                <NavLink
                  to={to}
                  end={end}
                  title={collapsed ? label : undefined}
                  className={({ isActive }) =>
                    cn(
                      'flex h-11 items-center gap-3 rounded-lg px-3 text-sm font-medium transition-colors',
                      'focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-emerald-600',
                      collapsed && 'justify-center px-0',
                      isActive ? 'bg-emerald-50 text-emerald-700' : 'text-slate-600 hover:bg-slate-100 hover:text-slate-900',
                    )
                  }
                >
                  <Icon className="size-5 shrink-0" aria-hidden />
                  <span className={collapsed ? 'sr-only' : 'truncate'}>{label}</span>
                </NavLink>
              </li>
            </HasPermission>
          ))}
        </ul>
      </nav>

      <div className="border-t border-slate-200 p-2">
        {!collapsed && (
          <div className="mb-2 px-3 pt-1">
            <p className="truncate text-sm font-medium text-slate-900">{user.email}</p>
            <p className="text-xs text-slate-500">{user.role}</p>
          </div>
        )}
        <button
          type="button"
          onClick={logout}
          title={collapsed ? 'Log out' : undefined}
          className={cn(
            'flex h-11 w-full items-center gap-3 rounded-lg px-3 text-sm font-medium text-slate-600 transition-colors hover:bg-red-50 hover:text-red-700',
            'focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-red-600',
            collapsed && 'justify-center px-0',
          )}
        >
          <LogOut className="size-5 shrink-0 rtl:-scale-x-100" aria-hidden />
          <span className={collapsed ? 'sr-only' : undefined}>Log out</span>
        </button>
      </div>
    </aside>
  )
}
