import { ChevronLeft, ChevronRight } from 'lucide-react'
import { cn } from '../lib/cn'

export interface PaginationProps {
  currentPage: number
  totalPages: number
  onPageChange: (page: number) => void
  disabled?: boolean
  className?: string
}

function getVisiblePages(current: number, total: number): (number | '...')[] {
  if (total <= 7) {
    return Array.from({ length: total }, (_, i) => i + 1)
  }
  if (current <= 4) {
    return [1, 2, 3, 4, 5, '...', total]
  }
  if (current >= total - 3) {
    return [1, '...', total - 4, total - 3, total - 2, total - 1, total]
  }
  return [1, '...', current - 1, current, current + 1, '...', total]
}

export function Pagination({
  currentPage,
  totalPages,
  onPageChange,
  disabled = false,
  className,
}: PaginationProps) {
  const safeTotal = Math.max(1, totalPages)
  const safeCurrent = Math.min(Math.max(1, currentPage), safeTotal)
  const hasPrev = safeCurrent > 1
  const hasNext = safeCurrent < safeTotal

  const visiblePages = getVisiblePages(safeCurrent, safeTotal)

  return (
    <nav
      aria-label="Pagination"
      className={cn('flex flex-wrap items-center justify-between gap-3 pt-3', className)}
    >
      {/* Mobile view: Compact Prev / Page Info / Next */}
      <div className="flex w-full items-center justify-between sm:hidden">
        <button
          type="button"
          onClick={() => onPageChange(safeCurrent - 1)}
          disabled={!hasPrev || disabled}
          aria-label="Previous page"
          className="inline-flex h-8 items-center gap-1 rounded-xl border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-700 shadow-2xs transition hover:bg-slate-50 disabled:cursor-not-allowed disabled:opacity-40"
        >
          <ChevronLeft className="size-3.5" aria-hidden />
          <span>Prev</span>
        </button>

        <span className="text-xs font-semibold tabular-nums text-slate-600">
          Page <strong className="text-slate-900">{safeCurrent}</strong> of{' '}
          <strong className="text-slate-900">{safeTotal}</strong>
        </span>

        <button
          type="button"
          onClick={() => onPageChange(safeCurrent + 1)}
          disabled={!hasNext || disabled}
          aria-label="Next page"
          className="inline-flex h-8 items-center gap-1 rounded-xl border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-700 shadow-2xs transition hover:bg-slate-50 disabled:cursor-not-allowed disabled:opacity-40"
        >
          <span>Next</span>
          <ChevronRight className="size-3.5" aria-hidden />
        </button>
      </div>

      {/* Desktop / Tablet view: Full Page Numbers */}
      <div className="hidden sm:flex sm:w-full sm:items-center sm:justify-between">
        <p className="text-xs font-medium text-slate-500">
          Page <span className="font-bold tabular-nums text-slate-800">{safeCurrent}</span> of{' '}
          <span className="font-bold tabular-nums text-slate-800">{safeTotal}</span>
        </p>

        <div className="flex items-center gap-1.5">
          <button
            type="button"
            onClick={() => onPageChange(safeCurrent - 1)}
            disabled={!hasPrev || disabled}
            aria-label="Previous page"
            className="inline-flex h-8 items-center gap-1 rounded-xl border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-700 shadow-2xs transition hover:bg-slate-50 hover:border-slate-300 disabled:cursor-not-allowed disabled:opacity-40"
          >
            <ChevronLeft className="size-3.5" aria-hidden />
            <span>Previous</span>
          </button>

          <div className="flex items-center gap-1">
            {visiblePages.map((p, idx) => {
              if (p === '...') {
                return (
                  <span
                    key={`ellipsis-${idx}`}
                    className="inline-flex size-8 items-center justify-center text-xs text-slate-400 select-none"
                  >
                    …
                  </span>
                )
              }

              const isActive = p === safeCurrent
              return (
                <button
                  key={p}
                  type="button"
                  onClick={() => onPageChange(p)}
                  disabled={disabled}
                  aria-current={isActive ? 'page' : undefined}
                  className={cn(
                    'inline-flex size-8 items-center justify-center rounded-xl text-xs font-semibold transition tabular-nums shadow-2xs',
                    isActive
                      ? 'bg-emerald-600 text-white shadow-xs font-bold'
                      : 'border border-slate-200 bg-white text-slate-700 hover:bg-slate-50 hover:border-slate-300',
                  )}
                >
                  {p}
                </button>
              )
            })}
          </div>

          <button
            type="button"
            onClick={() => onPageChange(safeCurrent + 1)}
            disabled={!hasNext || disabled}
            aria-label="Next page"
            className="inline-flex h-8 items-center gap-1 rounded-xl border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-700 shadow-2xs transition hover:bg-slate-50 hover:border-slate-300 disabled:cursor-not-allowed disabled:opacity-40"
          >
            <span>Next</span>
            <ChevronRight className="size-3.5" aria-hidden />
          </button>
        </div>
      </div>
    </nav>
  )
}

