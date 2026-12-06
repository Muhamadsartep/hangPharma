import { Loader2, Plus, RotateCw, Search, X } from 'lucide-react'
import { useEffect, useId, useRef, useState, type KeyboardEvent } from 'react'
import { useDebouncedValue } from '../../hooks/useDebouncedValue'
import { cn } from '../../lib/cn'
import { useAuthStore, type UserRole } from '../auth/auth.store'
import { NewProductForm } from './NewProductForm'
import { StockBadge } from './StockBadge'
import type { Product } from './products.api'
import { invalidateProductSearchCache, useProductSearch } from './useProductSearch'

const SEARCH_DEBOUNCE_MS = 250
const PRODUCT_CREATOR_ROLES: readonly UserRole[] = ['Admin', 'Pharmacist']

interface ProductSelectorProps {
  open: boolean
  onClose: () => void
  onSelect: (product: Product) => void
  title?: string
}

/**
 * Modal product picker on a native <dialog>: focus trap, Escape, inert background and focus
 * restoration come from the platform. Full-screen sheet on mobile, centered panel from `sm:`.
 */
export function ProductSelector({ open, onClose, onSelect, title = 'Select product' }: ProductSelectorProps) {
  const dialogRef = useRef<HTMLDialogElement>(null)
  const titleId = useId()

  useEffect(() => {
    const dialog = dialogRef.current
    if (!dialog) return
    if (open && !dialog.open) {
      dialog.showModal()
      dialog.querySelector<HTMLElement>('[data-autofocus]')?.focus()
    }
    if (!open && dialog.open) dialog.close()
  }, [open])

  useEffect(() => {
    if (!open) return
    const root = document.documentElement
    const previous = root.style.overflow
    root.style.overflow = 'hidden'
    return () => {
      root.style.overflow = previous
    }
  }, [open])

  return (
    <dialog
      ref={dialogRef}
      aria-labelledby={titleId}
      onClose={onClose}
      onClick={(e) => {
        if (e.target === e.currentTarget) onClose()
      }}
      className={cn(
        'm-0 h-dvh max-h-none w-full max-w-full bg-white p-0 text-slate-900 backdrop:bg-slate-900/50 backdrop:backdrop-blur-[2px] overflow-hidden',
        'sm:m-auto sm:h-[min(42rem,85dvh)] sm:w-[95vw] sm:max-w-lg sm:rounded-2xl sm:shadow-2xl',
      )}
    >
      {open && (
        <SelectorBody
          titleId={titleId}
          title={title}
          onClose={onClose}
          onSelect={(product) => {
            onSelect(product)
            onClose()
          }}
        />
      )}
    </dialog>
  )
}

interface SelectorBodyProps {
  titleId: string
  title: string
  onClose: () => void
  onSelect: (product: Product) => void
}

function SelectorBody({ titleId, title, onClose, onSelect }: SelectorBodyProps) {
  const role = useAuthStore((s) => s.user?.role)
  const canCreate = role !== undefined && PRODUCT_CREATOR_ROLES.includes(role)

  const [mode, setMode] = useState<'search' | 'create'>('search')
  const [itemName, setItemName] = useState('')
  const [tradeName, setTradeName] = useState('')
  const [barcode, setBarcode] = useState('')
  const debouncedItemName = useDebouncedValue(itemName.trim(), SEARCH_DEBOUNCE_MS)
  const debouncedTradeName = useDebouncedValue(tradeName.trim(), SEARCH_DEBOUNCE_MS)
  const debouncedBarcode = useDebouncedValue(barcode.trim(), SEARCH_DEBOUNCE_MS)
  const search = useProductSearch(debouncedItemName, debouncedTradeName, debouncedBarcode)
  const items = search.items

  /** Active index is scoped to the result list it was set on; a new list implicitly resets it to 0. */
  const [active, setActive] = useState<{ items: Product[]; index: number }>({ items, index: 0 })
  const activeIndex = active.items === items ? active.index : 0
  const setActiveIndex = (next: (current: number) => number) =>
    setActive((prev) => ({ items, index: next(prev.items === items ? prev.index : 0) }))

  const listId = useId()
  const itemNameRef = useRef<HTMLInputElement>(null)

  const isStale =
    itemName.trim() !== debouncedItemName ||
    tradeName.trim() !== debouncedTradeName ||
    barcode.trim() !== debouncedBarcode ||
    search.status === 'loading'
  const activeOptionId = items[activeIndex] ? `${listId}-${activeIndex}` : undefined
  const createSeed = itemName.trim() || tradeName.trim() || barcode.trim()

  useEffect(() => {
    if (!activeOptionId) return
    document.getElementById(activeOptionId)?.scrollIntoView({ block: 'nearest' })
  }, [activeOptionId])

  useEffect(() => {
    if (mode === 'search') itemNameRef.current?.focus()
  }, [mode])

  const onInputKeyDown = (e: KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'ArrowDown') {
      e.preventDefault()
      setActiveIndex((i) => Math.min(i + 1, Math.max(items.length - 1, 0)))
    } else if (e.key === 'ArrowUp') {
      e.preventDefault()
      setActiveIndex((i) => Math.max(i - 1, 0))
    } else if (e.key === 'Enter') {
      e.preventDefault()
      const product = items[activeIndex]
      if (product && !isStale) onSelect(product)
    }
  }

  if (mode === 'create') {
    return (
      <div
        className="flex h-full flex-col pt-[env(safe-area-inset-top)]"
        onKeyDown={(e) => {
          if (e.key === 'Escape') {
            e.preventDefault()
            e.stopPropagation()
            setMode('search')
          }
        }}
      >
        <NewProductForm
          initialName={itemName.trim()}
          onCancel={() => setMode('search')}
          onCreated={(product) => {
            invalidateProductSearchCache()
            onSelect(product)
          }}
        />
      </div>
    )
  }

  return (
    <div className="flex h-full flex-col pt-[env(safe-area-inset-top)]">
      <div className="flex shrink-0 items-center justify-between gap-2 px-4 pt-4 pb-3 border-b border-slate-100">
        <h2 id={titleId} className="truncate text-lg font-semibold tracking-tight">
          {title}
        </h2>
        <button
          type="button"
          onClick={onClose}
          aria-label="Close"
          className="inline-flex size-10 shrink-0 items-center justify-center rounded-lg text-slate-500 hover:bg-slate-100 hover:text-slate-900 focus-visible:outline-2 focus-visible:outline-emerald-600"
        >
          <X className="size-5" aria-hidden />
        </button>
      </div>

      <div className="space-y-2 px-4 pb-3">
        <SearchField
          inputRef={itemNameRef}
          autofocus
          listId={listId}
          activeOptionId={activeOptionId}
          label="Search by item name"
          placeholder="Item name…"
          value={itemName}
          stale={isStale}
          onChange={setItemName}
          onKeyDown={onInputKeyDown}
        />
        <SearchField
          listId={listId}
          activeOptionId={activeOptionId}
          label="Search by trade name"
          placeholder="Trade name…"
          value={tradeName}
          stale={false}
          onChange={setTradeName}
          onKeyDown={onInputKeyDown}
        />
        <SearchField
          listId={listId}
          activeOptionId={activeOptionId}
          label="Search by barcode"
          placeholder="Barcode…"
          value={barcode}
          stale={false}
          onChange={setBarcode}
          onKeyDown={onInputKeyDown}
        />
      </div>

      <div className="min-h-0 flex-1 overflow-y-auto border-t border-slate-100" aria-busy={isStale}>
        {search.status === 'error' ? (
          <div role="alert" className="flex flex-col items-center gap-3 px-6 py-10 text-center text-sm text-slate-600">
            <p>{search.error}</p>
            <button
              type="button"
              onClick={search.reload}
              className="inline-flex items-center gap-2 rounded-lg border border-slate-300 px-3 py-2 font-medium text-slate-700 hover:bg-slate-50"
            >
              <RotateCw className="size-4" aria-hidden /> Retry
            </button>
          </div>
        ) : items.length === 0 && !isStale ? (
          <div className="px-6 py-10 text-center text-sm text-slate-500">
            {debouncedItemName || debouncedTradeName || debouncedBarcode
              ? 'No products match'
              : 'No products'}
          </div>
        ) : (
          <ul id={listId} role="listbox" aria-label="Products" className={cn('py-1', isStale && 'opacity-60')}>
            {items.map((product, index) => (
              <li
                key={product.id}
                id={`${listId}-${index}`}
                role="option"
                aria-selected={index === activeIndex}
                onMouseMove={() => setActiveIndex(() => index)}
                onClick={() => onSelect(product)}
                className={cn(
                  'mx-1 sm:mx-2 flex cursor-pointer items-center justify-between gap-2 sm:gap-3 rounded-lg px-2.5 sm:px-3 py-2.5',
                  index === activeIndex ? 'bg-emerald-50' : 'hover:bg-slate-50',
                )}
              >
                <div className="min-w-0 flex-1">
                  <p className="truncate text-sm font-bold text-slate-900">{product.tradeName || product.itemName}</p>
                  <p className="truncate text-xs text-slate-500">
                    {[product.tradeName ? product.itemName : null, product.barcode].filter(Boolean).join(' · ')}
                  </p>
                </div>
                <StockBadge stock={product.stock} productId={product.id} className="shrink-0" />
                {product.bonus ? (
                  <span className="shrink-0 text-xs font-medium text-emerald-700 bg-emerald-50 px-2 py-0.5 rounded-md whitespace-nowrap">
                    Bonus: {product.bonus}
                  </span>
                ) : null}
              </li>
            ))}
          </ul>
        )}
      </div>

      {canCreate && (
        <div className="border-t border-slate-200 px-4 py-3 pb-[max(0.75rem,env(safe-area-inset-bottom))]">
          <button
            type="button"
            onClick={() => setMode('create')}
            className="inline-flex h-11 w-full items-center justify-center gap-2 rounded-lg border border-dashed border-emerald-400 text-sm font-semibold text-emerald-700 hover:bg-emerald-50 focus-visible:outline-2 focus-visible:outline-emerald-600"
          >
            <Plus className="size-4" aria-hidden />
            New product{createSeed ? ` “${createSeed}”` : ''}
          </button>
        </div>
      )}
    </div>
  )
}

interface SearchFieldProps {
  inputRef?: { current: HTMLInputElement | null }
  autofocus?: boolean
  listId: string
  activeOptionId: string | undefined
  label: string
  placeholder: string
  value: string
  stale: boolean
  onChange: (value: string) => void
  onKeyDown: (e: KeyboardEvent<HTMLInputElement>) => void
}

function SearchField({
  inputRef,
  autofocus,
  listId,
  activeOptionId,
  label,
  placeholder,
  value,
  stale,
  onChange,
  onKeyDown,
}: SearchFieldProps) {
  return (
    <div className="relative">
      <Search className="pointer-events-none absolute start-3 top-1/2 size-4 -translate-y-1/2 text-slate-400" aria-hidden />
      <input
        ref={inputRef}
        data-autofocus={autofocus ? '' : undefined}
        type="search"
        role="combobox"
        aria-expanded="true"
        aria-controls={listId}
        aria-activedescendant={activeOptionId}
        aria-autocomplete="list"
        aria-label={label}
        placeholder={placeholder}
        autoComplete="off"
        spellCheck={false}
        enterKeyHint="search"
        value={value}
        onChange={(e) => onChange(e.target.value)}
        onKeyDown={onKeyDown}
        className="block h-11 w-full rounded-lg border border-slate-300 bg-white ps-9 pe-9 text-base outline-none focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20 sm:text-sm"
      />
      {stale && <Loader2 className="absolute end-3 top-1/2 size-4 -translate-y-1/2 animate-spin text-slate-400" aria-hidden />}
    </div>
  )
}
