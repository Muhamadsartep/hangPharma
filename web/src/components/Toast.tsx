import { AlertCircle, CheckCircle2, Info, X } from 'lucide-react'
import { cn } from '../lib/cn'
import { useToastStore } from './toast.store'

export function ToastContainer() {
  const toasts = useToastStore((s) => s.toasts)
  const removeToast = useToastStore((s) => s.removeToast)

  if (toasts.length === 0) return null

  return (
    <div
      aria-live="polite"
      className="pointer-events-none fixed top-4 right-4 left-4 sm:left-auto z-50 flex flex-col gap-2 sm:max-w-sm"
    >
      {toasts.map((t) => (
        <div
          key={t.id}
          className={cn(
            'pointer-events-auto flex items-center justify-between gap-3 rounded-xl border px-3.5 py-2.5 shadow-lg backdrop-blur-xs text-xs font-medium transition-all duration-200 animate-in fade-in slide-in-from-top-2',
            t.type === 'success' && 'border-emerald-200 bg-white text-emerald-900',
            t.type === 'error' && 'border-red-200 bg-white text-red-900',
            t.type === 'info' && 'border-slate-200 bg-white text-slate-800',
          )}
        >
          <div className="flex items-center gap-2">
            {t.type === 'success' && <CheckCircle2 className="size-4 shrink-0 text-emerald-600" />}
            {t.type === 'error' && <AlertCircle className="size-4 shrink-0 text-red-600" />}
            {t.type === 'info' && <Info className="size-4 shrink-0 text-slate-600" />}
            <span>{t.message}</span>
          </div>
          <button
            type="button"
            onClick={() => removeToast(t.id)}
            className="text-slate-400 hover:text-slate-600 p-0.5 rounded transition"
            aria-label="Close notification"
          >
            <X className="size-3.5" />
          </button>
        </div>
      ))}
    </div>
  )
}
