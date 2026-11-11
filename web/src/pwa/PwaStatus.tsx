import { AlertTriangle, CloudUpload, RefreshCw, WifiOff, X } from 'lucide-react'
import type { ReactNode } from 'react'
import { useRegisterSW } from 'virtual:pwa-register/react'
import { cn } from '../lib/cn'
import { useSyncStore } from './sync.store'

const UPDATE_CHECK_INTERVAL_MS = 60 * 60_000

function Banner({ tone, children }: { tone: 'info' | 'warn' | 'error'; children: ReactNode }) {
  return (
    <div
      className={cn(
        'pointer-events-auto flex items-center gap-3 rounded-xl border px-4 py-3 text-sm shadow-lg',
        tone === 'info' && 'border-emerald-200 bg-white text-slate-800',
        tone === 'warn' && 'border-amber-200 bg-amber-50 text-amber-900',
        tone === 'error' && 'border-red-200 bg-red-50 text-red-800',
      )}
    >
      {children}
    </div>
  )
}

export function PwaStatus() {
  const {
    needRefresh: [needRefresh, setNeedRefresh],
    updateServiceWorker,
  } = useRegisterSW({
    onRegisteredSW(_url, registration) {
      if (!registration) return
      setInterval(() => {
        if (navigator.onLine) void registration.update()
      }, UPDATE_CHECK_INTERVAL_MS)
    },
    onRegisterError(error: unknown) {
      console.error('Service worker registration failed', error)
    },
  })

  const isOnline = useSyncStore((s) => s.isOnline)
  const queueSize = useSyncStore((s) => s.queueSize)
  const replayBlocked = useSyncStore((s) => s.replayBlocked)
  const failures = useSyncStore((s) => s.failures)
  const dismissFailure = useSyncStore((s) => s.dismissFailure)

  const hasContent = needRefresh || !isOnline || queueSize > 0 || failures.length > 0
  if (!hasContent) return null

  return (
    <div
      aria-live="polite"
      className="pointer-events-none fixed inset-x-3 bottom-[calc(4.75rem+env(safe-area-inset-bottom))] z-50 flex flex-col gap-2 md:inset-x-auto md:end-6 md:bottom-6 md:w-96"
    >
      {needRefresh && (
        <Banner tone="info">
          <RefreshCw className="size-4 shrink-0 text-emerald-600" aria-hidden />
          <span className="flex-1">A new version is available.</span>
          <button
            type="button"
            onClick={() => void updateServiceWorker(true)}
            className="rounded-md bg-emerald-600 px-3 py-1.5 text-xs font-semibold text-white hover:bg-emerald-700"
          >
            Reload
          </button>
          <button type="button" onClick={() => setNeedRefresh(false)} aria-label="Dismiss" className="text-slate-400 hover:text-slate-700">
            <X className="size-4" aria-hidden />
          </button>
        </Banner>
      )}

      {!isOnline && (
        <Banner tone="warn">
          <WifiOff className="size-4 shrink-0" aria-hidden />
          <span className="flex-1">Offline. Submitted orders are saved and will sync automatically.</span>
        </Banner>
      )}

      {queueSize > 0 && (
        <Banner tone={replayBlocked ? 'warn' : 'info'}>
          <CloudUpload className="size-4 shrink-0 text-emerald-600" aria-hidden />
          <span className="flex-1">
            {queueSize} order {queueSize === 1 ? 'batch' : 'batches'} waiting to sync
            {replayBlocked && ' — sign in to resume'}
          </span>
        </Banner>
      )}

      {failures.map((failure) => (
        <Banner key={failure.idempotencyKey} tone="error">
          <AlertTriangle className="size-4 shrink-0" aria-hidden />
          <span className="flex-1">
            A queued order batch was rejected by the server
            {failure.errorCode ? ` (${failure.errorCode})` : ` (HTTP ${failure.status})`}. Re-enter it manually.
          </span>
          <button
            type="button"
            onClick={() => dismissFailure(failure.idempotencyKey)}
            aria-label="Dismiss"
            className="text-red-400 hover:text-red-700"
          >
            <X className="size-4" aria-hidden />
          </button>
        </Banner>
      ))}
    </div>
  )
}
