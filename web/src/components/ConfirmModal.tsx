import { useEffect, useId, useState, type ReactNode } from 'react'
import { AlertTriangle, Trash2, Info, Loader2, X } from 'lucide-react'
import { cn } from '../lib/cn'

export type ConfirmVariant = 'danger' | 'warning' | 'primary' | 'neutral'

export interface ConfirmModalProps {
  open: boolean
  title: ReactNode
  description?: ReactNode
  confirmText?: string
  cancelText?: string
  variant?: ConfirmVariant
  icon?: 'trash' | 'warning' | 'info' | 'none'
  busy?: boolean
  onConfirm: () => void | Promise<void>
  onClose: () => void
}

export function ConfirmModal({
  open,
  title,
  description,
  confirmText,
  cancelText = 'Cancel',
  variant = 'danger',
  icon,
  busy = false,
  onConfirm,
  onClose,
}: ConfirmModalProps) {
  const [internalBusy, setInternalBusy] = useState(false)
  const isBusy = busy || internalBusy
  const titleId = useId()
  const descId = useId()

  // Close on Escape key
  useEffect(() => {
    if (!open) return
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape' && !isBusy) {
        onClose()
      }
    }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [open, isBusy, onClose])

  // Prevent background scrolling while open
  useEffect(() => {
    if (open) {
      const originalOverflow = document.body.style.overflow
      document.body.style.overflow = 'hidden'
      return () => {
        document.body.style.overflow = originalOverflow
      }
    }
  }, [open])

  if (!open) return null

  // Resolved confirm button text based on variant if not explicitly provided
  const resolvedConfirmText =
    confirmText ??
    (variant === 'danger' ? 'Delete' : variant === 'warning' ? 'Proceed' : 'Confirm')

  // Resolved icon
  const resolvedIcon = icon ?? (variant === 'danger' ? 'trash' : variant === 'warning' ? 'warning' : 'info')

  const handleConfirmClick = async () => {
    if (isBusy) return
    try {
      const result = onConfirm()
      if (result && typeof result.then === 'function') {
        setInternalBusy(true)
        await result
      }
    } finally {
      setInternalBusy(false)
    }
  }

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-labelledby={titleId}
      aria-describedby={description ? descId : undefined}
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-slate-900/60 backdrop-blur-sm transition-opacity animate-in fade-in duration-150"
      onClick={(e) => {
        if (e.target === e.currentTarget && !isBusy) {
          onClose()
        }
      }}
    >
      <div
        className="w-full max-w-md bg-white rounded-2xl shadow-2xl border border-slate-100 overflow-hidden transform transition-all animate-in zoom-in-95 duration-150"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="p-6">
          <div className="flex items-start gap-4">
            {resolvedIcon !== 'none' && (
              <div
                className={cn(
                  'shrink-0 size-11 rounded-2xl flex items-center justify-center',
                  variant === 'danger' && 'bg-rose-50 text-rose-600 border border-rose-100',
                  variant === 'warning' && 'bg-amber-50 text-amber-600 border border-amber-100',
                  variant === 'primary' && 'bg-indigo-50 text-indigo-600 border border-indigo-100',
                  variant === 'neutral' && 'bg-slate-100 text-slate-600 border border-slate-200',
                )}
              >
                {resolvedIcon === 'trash' && <Trash2 className="size-5" aria-hidden="true" />}
                {resolvedIcon === 'warning' && <AlertTriangle className="size-5" aria-hidden="true" />}
                {resolvedIcon === 'info' && <Info className="size-5" aria-hidden="true" />}
              </div>
            )}

            <div className="flex-1 min-w-0 pt-0.5">
              <h3 id={titleId} className="text-base font-semibold text-slate-900 leading-snug">
                {title}
              </h3>
              {description && (
                <div id={descId} className="mt-2 text-sm text-slate-500 leading-relaxed">
                  {description}
                </div>
              )}
            </div>

            <button
              type="button"
              disabled={isBusy}
              onClick={onClose}
              aria-label="Close"
              className="shrink-0 -mr-2 -mt-2 p-1.5 rounded-lg text-slate-400 hover:text-slate-600 hover:bg-slate-100 transition-colors disabled:opacity-50"
            >
              <X className="size-4" aria-hidden="true" />
            </button>
          </div>

          <div className="mt-6 flex items-center justify-end gap-3">
            <button
              type="button"
              disabled={isBusy}
              onClick={onClose}
              className="h-10 px-4 rounded-xl border border-slate-200 bg-white text-sm font-medium text-slate-700 hover:bg-slate-50 transition-colors disabled:opacity-50"
            >
              {cancelText}
            </button>
            <button
              type="button"
              disabled={isBusy}
              onClick={() => void handleConfirmClick()}
              className={cn(
                'inline-flex h-10 px-5 items-center justify-center gap-2 rounded-xl text-sm font-semibold transition-colors disabled:opacity-60 shadow-sm focus:outline-none focus:ring-2 focus:ring-offset-1',
                variant === 'danger' &&
                  'bg-rose-600 hover:bg-rose-700 text-white focus:ring-rose-500',
                variant === 'warning' &&
                  'bg-amber-600 hover:bg-amber-700 text-white focus:ring-amber-500',
                variant === 'primary' &&
                  'bg-indigo-600 hover:bg-indigo-700 text-white focus:ring-indigo-500',
                variant === 'neutral' &&
                  'bg-slate-900 hover:bg-slate-800 text-white focus:ring-slate-900',
              )}
            >
              {isBusy && <Loader2 className="size-4 animate-spin" aria-hidden="true" />}
              {resolvedConfirmText}
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}
