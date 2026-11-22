import { AlertTriangle, Loader2, Plus, RotateCw, Search } from 'lucide-react'
import { useEffect, useId, useMemo, useRef, useState, type KeyboardEvent, type ReactNode } from 'react'
import { useDebouncedValue } from '../../hooks/useDebouncedValue'
import { cn } from '../../lib/cn'
import { StockBadge } from '../products/StockBadge'
import type { Product } from '../products/products.api'
import { useProductSearch } from '../products/useProductSearch'

const SEARCH_DEBOUNCE_MS = 200

interface OrderQuickSearchProps {
  addedIds: ReadonlySet<string>
  disabled?: boolean
  onAdd: (product: Product) => void
  label?: string
  addText?: string
  addAgainText?: string
  extraAction?: ReactNode
  onToggleIssue?: (product: Product, e: React.MouseEvent) => void
}

export function OrderQuickSearch({
  addedIds,
  disabled,
  onAdd,
  label = 'Quick add',
  addText = 'Add',
  addAgainText = 'Add +1',
  extraAction,
  onToggleIssue,
}: OrderQuickSearchProps) {
  const [query, setQuery] = useState('')
  const debounced = useDebouncedValue(query.trim(), SEARCH_DEBOUNCE_MS)
  const hasQuery = debounced.length > 0
  const search = useProductSearch('', '', '', hasQuery ? debounced : '', hasQuery)
  // Directly trust the backend's ranked search results (multi-word, fuzzy & barcode matches)
  const items = useMemo(() => (hasQuery ? search.items : []), [hasQuery, search.items])
  const stale = query.trim() !== debounced || (hasQuery && search.status === 'loading')

  const listId = useId()
  const inputRef = useRef<HTMLInputElement>(null)
  const [active, setActive] = useState<{ items: Product[]; index: number }>({ items, index: 0 })
  const clampedIndex = active.items === items ? Math.min(active.index, Math.max(items.length - 1, 0)) : 0
  const setActiveIndex = (next: (current: number) => number) =>
    setActive((prev) => ({ items, index: next(prev.items === items ? prev.index : 0) }))
  const activeOptionId = items[clampedIndex] ? `${listId}-${clampedIndex}` : undefined

  useEffect(() => {
    if (!activeOptionId) return
    document.getElementById(activeOptionId)?.scrollIntoView({ block: 'nearest' })
  }, [activeOptionId])

  const add = (product: Product) => {
    onAdd(product)
    setQuery('')
    inputRef.current?.focus()
  }

  const onKeyDown = (e: KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'ArrowDown') {
      e.preventDefault()
      setActiveIndex((i) => Math.min(i + 1, Math.max(items.length - 1, 0)))
    } else if (e.key === 'ArrowUp') {
      e.preventDefault()
      setActiveIndex((i) => Math.max(i - 1, 0))
    } else if (e.key === 'Enter') {
      e.preventDefault()
      const product = items[clampedIndex]
      if (product && !stale && !disabled) add(product)
    } else if (e.key === 'Escape') {
      setQuery('')
    }
  }

  return (
    <div className="rounded-2xl border border-slate-200/80 bg-white p-3.5 sm:p-4 shadow-sm">
      <label htmlFor={listId + '-q'} className="mb-1.5 block text-sm font-semibold text-slate-800">
        {label}
      </label>
      <div className="flex items-center gap-2">
        <div className="relative flex-1">
          <Search className="pointer-events-none absolute start-3.5 top-1/2 size-4 -translate-y-1/2 text-slate-400" aria-hidden />
          <input
            id={listId + '-q'}
            ref={inputRef}
            type="search"
            role="combobox"
            aria-expanded={hasQuery}
            aria-controls={listId}
            aria-activedescendant={activeOptionId}
            aria-autocomplete="list"
            placeholder="Search by item name or treatment name..."
            autoComplete="off"
            spellCheck={false}
            enterKeyHint="search"
            disabled={disabled}
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            onKeyDown={onKeyDown}
            className="block h-12 w-full rounded-xl border border-slate-200/80 bg-slate-50/70 ps-10 pe-10 text-[16px] sm:text-base outline-none transition-all placeholder:text-slate-400 focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
          />
          {stale && hasQuery && (
            <Loader2 className="absolute end-3.5 top-1/2 size-4 -translate-y-1/2 animate-spin text-slate-400" aria-hidden />
          )}
        </div>
        {extraAction}
      </div>

      {hasQuery && (
        <div className="mt-2.5 max-h-72 overflow-y-auto rounded-xl border border-slate-200/80 bg-white shadow-lg" aria-busy={stale}>
          {search.status === 'error' ? (
            <div role="alert" className="flex flex-col items-center gap-2 px-4 py-6 text-center text-sm text-slate-600">
              <p>{search.error}</p>
              <button
                type="button"
                onClick={search.reload}
                className="inline-flex items-center gap-2 rounded-lg border border-slate-300 px-3 py-1.5 font-medium text-slate-700 hover:bg-slate-50"
              >
                <RotateCw className="size-4" aria-hidden /> Retry
              </button>
            </div>
          ) : items.length === 0 && !stale ? (
            <p className="px-4 py-6 text-center text-sm text-slate-500">No products match</p>
          ) : (
            <ul id={listId} role="listbox" aria-label="Search results" className={cn('divide-y divide-slate-100', stale && 'opacity-60')}>
              {items.map((product, index) => {
                const onOrder = addedIds.has(product.id)
                return (
                  <li
                    key={product.id}
                    id={`${listId}-${index}`}
                    role="option"
                    aria-selected={index === clampedIndex}
                    className={cn(
                      'flex items-center gap-3 px-3 py-2.5',
                      index === clampedIndex ? 'bg-emerald-50' : 'bg-white',
                    )}
                    onMouseMove={() => setActiveIndex(() => index)}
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
                    {onToggleIssue && (
                      <button
                        type="button"
                        onClick={(e) => onToggleIssue(product, e)}
                        title={product.hasIssue ? 'Flagged issue (Click to unflag)' : 'Flag product issue'}
                        aria-label={product.hasIssue ? 'Remove issue flag' : 'Flag product issue'}
                        className={cn(
                          'inline-flex items-center justify-center size-8 rounded-lg transition-all shrink-0',
                          product.hasIssue
                            ? 'bg-red-100 text-red-600 hover:bg-red-200 border border-red-300'
                            : 'text-slate-300 hover:text-red-500 hover:bg-red-50 border border-transparent',
                        )}
                      >
                        <AlertTriangle
                          className={cn('size-3.5', product.hasIssue ? 'fill-red-600 text-red-600' : 'text-slate-300 hover:text-red-500')}
                        />
                      </button>
                    )}
                    <StockBadge stock={product.stock} productId={product.id} />
                    <button
                      type="button"
                      disabled={disabled}
                      onClick={() => add(product)}
                      className={cn(
                        'inline-flex h-9 shrink-0 items-center gap-1 rounded-lg px-3 text-sm font-semibold',
                        onOrder
                          ? 'bg-emerald-50 text-emerald-800 hover:bg-emerald-100'
                          : 'bg-emerald-600 text-white hover:bg-emerald-700',
                      )}
                    >
                      <Plus className="size-4" aria-hidden />
                      {onOrder ? addAgainText : addText}
                    </button>
                  </li>
                )
              })}
            </ul>
          )}
        </div>
      )}
    </div>
  )
}
