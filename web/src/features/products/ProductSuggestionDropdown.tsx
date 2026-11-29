import { AlertTriangle, Loader2, RotateCw } from 'lucide-react'
import { cn } from '../../lib/cn'
import { StockBadge } from './StockBadge'
import type { Product } from './products.api'

interface ProductSuggestionDropdownProps {
  items: Product[]
  status: 'loading' | 'success' | 'error'
  error: string | null
  stale: boolean
  selectedIndex: number
  onSelect: (product: Product) => void
  onRetry: () => void
  emptyText?: string
}

export function ProductSuggestionDropdown({
  items,
  status,
  error,
  stale,
  selectedIndex,
  onSelect,
  onRetry,
  emptyText = 'No products match',
}: ProductSuggestionDropdownProps) {
  return (
    <div
      className="absolute start-0 end-0 top-full z-30 mt-1.5 max-h-72 overflow-y-auto rounded-xl border border-slate-200/80 bg-white shadow-xl"
      aria-busy={stale}
    >
      {status === 'error' ? (
        <div role="alert" className="flex flex-col items-center gap-2 px-4 py-5 text-center text-sm text-slate-600">
          <p>{error}</p>
          <button
            type="button"
            onMouseDown={(e) => {
              e.preventDefault()
              onRetry()
            }}
            className="inline-flex items-center gap-2 rounded-lg border border-slate-300 px-3 py-1.5 font-medium text-slate-700 hover:bg-slate-50"
          >
            <RotateCw className="size-4" aria-hidden /> Retry
          </button>
        </div>
      ) : items.length === 0 && stale ? (
        <div className="flex items-center gap-2 px-3.5 py-3 text-xs text-slate-400">
          <Loader2 className="size-3.5 animate-spin text-emerald-600" aria-hidden />
          <span>Searching catalog...</span>
        </div>
      ) : items.length === 0 ? (
        <div className="px-3.5 py-2.5 text-xs text-slate-400 italic">{emptyText}</div>
      ) : (
        <ul role="listbox" aria-label="Search suggestions" className={cn('divide-y divide-slate-100', stale && 'opacity-60')}>
          {items.map((product, idx) => (
            <li
              key={product.id}
              role="option"
              aria-selected={idx === selectedIndex}
              onMouseDown={(e) => {
                e.preventDefault()
                onSelect(product)
              }}
              className={cn(
                'flex items-center justify-between gap-3 px-3 py-2.5 cursor-pointer transition',
                idx === selectedIndex ? 'bg-emerald-50' : 'bg-white hover:bg-slate-50',
              )}
            >
              <div className="min-w-0 flex-1">
                <div className="flex items-center gap-1.5 flex-wrap">
                  <p className={cn('text-sm font-semibold', product.hasIssue ? 'text-red-950' : 'text-slate-900')}>
                    {product.itemName}
                  </p>
                  {product.tradeName && (
                    <span className="inline-flex items-center rounded-md bg-emerald-50 px-2 py-0.5 text-xs font-bold text-emerald-800 border border-emerald-200/80">
                      {product.tradeName}
                    </span>
                  )}
                  {product.hasIssue && (
                    <span className="inline-flex items-center gap-1 rounded bg-red-100 px-1.5 py-0.5 text-[10px] font-bold text-red-700 shrink-0">
                      <AlertTriangle className="size-2.5" /> Issue
                    </span>
                  )}
                </div>
                <p className="truncate text-xs text-slate-500 mt-0.5">
                  {[
                    product.barcode ? `Barcode: ${product.barcode}` : null,
                    product.bonus ? `Bonus: ${product.bonus}` : null,
                  ]
                    .filter(Boolean)
                    .join(' · ')}
                </p>
              </div>
              <StockBadge stock={product.stock} productId={product.id} />
            </li>
          ))}
        </ul>
      )}
    </div>
  )
}
