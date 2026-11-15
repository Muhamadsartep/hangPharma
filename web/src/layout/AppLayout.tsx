import { Outlet } from 'react-router'
import { ToastContainer } from '../components/Toast'
import { BottomNav } from './BottomNav'
import { MobileHeader } from './MobileHeader'
import { Sidebar } from './Sidebar'

export function AppLayout() {
  return (
    <div className="flex min-h-dvh w-full max-w-full overflow-x-hidden">
      <a
        href="#main-content"
        className="sr-only focus:not-sr-only focus:fixed focus:start-4 focus:top-4 focus:z-50 focus:rounded-lg focus:bg-white focus:px-4 focus:py-2 focus:shadow-lg"
      >
        Skip to content
      </a>

      <Sidebar />

      <div className="flex min-w-0 flex-1 flex-col overflow-x-hidden">
        <MobileHeader />
        <main
          id="main-content"
          tabIndex={-1}
          className="flex-1 min-w-0 w-full max-w-full px-3 sm:px-4 pt-3 sm:pt-4 pb-[calc(6rem+env(safe-area-inset-bottom))] focus:outline-none md:px-8 md:py-8"
        >
          <div className="mx-auto w-full max-w-7xl min-w-0">
            <Outlet />
          </div>
        </main>
      </div>

      <BottomNav />
      <ToastContainer />
    </div>
  )
}
