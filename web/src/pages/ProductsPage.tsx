import { FileSpreadsheet, Filter, Loader2, Pencil, Plus, RotateCw, Search } from 'lucide-react'
import { useEffect, useRef, useState } from 'react'
import { PageHeader } from '../components/PageHeader'
import { Pagination } from '../components/Pagination'
import { toast } from '../components/toast.store'
import { MANAGER_ROLES } from '../features/auth/permissions'
import { useHasRole } from '../features/auth/useHasRole'
import { ProductFormModal } from '../features/products/ProductFormModal'
import { ProductImportModal } from '../features/products/ProductImportModal'
import { StockBadge } from '../features/products/StockBadge'
import { searchProducts, updateProduct, type Product } from '../features/products/products.api'
import { invalidateProductSearchCache } from '../features/products/useProductSearch'
import { useDebouncedValue } from '../hooks/useDebouncedValue'
import { usePaginationLimit } from '../hooks/usePaginationLimit'
import { ApiError, NetworkError } from '../lib/api'
import { cn } from '../lib/cn'

const SEARCH_DEBOUNCE_MS = 250

const fetchError = (err: unknown): string =>
  err instanceof NetworkError
    ? 'Offline: product list needs a connection.'
    : err instanceof ApiError
      ? err.message
      : 'Could not load products.'

interface PageSettled {
  key: string
  items: Product[]
  total: number
  page: number
  totalPages: number
  error: string | null
}

export default function ProductsPage() {
  const isManager = useHasRole(MANAGER_ROLES)
  const limit = usePaginationLimit()

  const [itemName, setItemName] = useState('')
  const [tradeName, setTradeName] = useState('')
  const [barcode, setBarcode] = useState('')
  const debouncedItem = useDebouncedValue(itemName.trim(), SEARCH_DEBOUNCE_MS)
  const debouncedTrade = useDebouncedValue(tradeName.trim(), SEARCH_DEBOUNCE_MS)
  const debouncedBarcode = useDebouncedValue(barcode.trim(), SEARCH_DEBOUNCE_MS)

  const [reloadToken, setReloadToken] = useState(0)

  // 1-based page state
  const [page, setPage] = useState(1)

  // Reset pagination when search query, reload token, or limit changes
  const searchKey = `${reloadToken}:${limit}:${debouncedItem}\u0000${debouncedTrade}\u0000${debouncedBarcode}`
  const [lastSearchKey, setLastSearchKey] = useState(searchKey)
  if (lastSearchKey !== searchKey) {
    setLastSearchKey(searchKey)
    setPage(1)
  }

  const requestKey = `${searchKey}:${page}`

  const [settled, setSettled] = useState<PageSettled | null>(null)
  const [addModalOpen, setAddModalOpen] = useState(false)
  const [editingProduct, setEditingProduct] = useState<Product | null>(null)
  const [importOpen, setImportOpen] = useState(false)
  const [notice, setNotice] = useState<string | null>(null)
  // Mobile collapsible filter panel (always open on desktop via CSS)
  const [isSearchExpanded, setIsSearchExpanded] = useState(false)

  const stale =
    itemName.trim() !== debouncedItem || tradeName.trim() !== debouncedTrade || barcode.trim() !== debouncedBarcode
  const hasActiveFilter = !!(itemName || tradeName || barcode)
  const current = settled?.key === requestKey ? settled : null
  const items = current?.items ?? settled?.items ?? []
  const total = current?.total ?? settled?.total ?? 0
  const totalPages = current?.totalPages ?? settled?.totalPages ?? (total > 0 ? Math.ceil(total / limit) : 1)
  const status: 'loading' | 'success' | 'error' = current == null ? 'loading' : current.error ? 'error' : 'success'

  useEffect(() => {
    const controller = new AbortController()
    const key = requestKey
    searchProducts(
      {
        ...(debouncedItem ? { itemName: debouncedItem } : {}),
        ...(debouncedTrade ? { tradeName: debouncedTrade } : {}),
        ...(debouncedBarcode ? { barcode: debouncedBarcode } : {}),
      },
      { page, limit, signal: controller.signal },
    )
      .then((res) => {
        setSettled({
          key,
          items: res.items,
          total: res.total,
          page: res.page,
          totalPages: res.totalPages,
          error: null,
        })
      })
      .catch((err: unknown) => {
        if (controller.signal.aborted) return
        setSettled({ key, items: [], total: 0, page, totalPages: 0, error: fetchError(err) })
      })
    return () => controller.abort()
  }, [requestKey, debouncedItem, debouncedTrade, debouncedBarcode, page, limit])

  const startItem = total === 0 ? 0 : (page - 1) * limit + 1
  const endItem = Math.min(page * limit, total)

  const handleProductBonusUpdated = (updated: Product) => {
    setSettled((prev) => {
      if (!prev) return prev
      return {
        ...prev,
        items: prev.items.map((p) => (p.id === updated.id ? updated : p)),
      }
    })
  }

  return (
    <>
      <PageHeader
        title="Products"
        actions={
          <div className="flex items-center gap-2">
            {/* Filter toggle — icon-only on mobile, hidden on desktop (always-on there) */}
            <button
              type="button"
              onClick={() => setIsSearchExpanded((v) => !v)}
              aria-label={isSearchExpanded ? 'Hide filters' : 'Show filters'}
              aria-expanded={isSearchExpanded}
              className={cn(
                'inline-flex items-center justify-center p-2 rounded-full transition-colors sm:hidden',
                hasActiveFilter || isSearchExpanded
                  ? 'bg-emerald-50 text-emerald-700 hover:bg-emerald-100'
                  : 'bg-slate-100 hover:bg-slate-200 text-slate-600',
              )}
            >
              <Filter className="size-4" aria-hidden />
            </button>
            {isManager && (
              <button
                type="button"
                onClick={() => setAddModalOpen(true)}
                aria-label="Add Product"
                className="inline-flex items-center gap-1.5 rounded-xl bg-emerald-600 px-2.5 py-2 text-xs font-semibold text-white hover:bg-emerald-700 transition shadow-xs"
              >
                <Plus className="size-4 shrink-0" aria-hidden />
                <span className="hidden sm:inline">Add Product</span>
              </button>
            )}
            {isManager && (
              <button
                type="button"
                onClick={() => setImportOpen(true)}
                aria-label="Import Excel"
                className="inline-flex items-center gap-1.5 rounded-xl border border-slate-300 bg-white px-2.5 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs"
              >
                <FileSpreadsheet className="size-3.5 text-slate-500 shrink-0" aria-hidden />
                <span className="hidden sm:inline">Import Excel</span>
              </button>
            )}
          </div>
        }
      />

      {/* Search Filters:
          - Mobile: hidden by default, revealed by toggle button above
          - Desktop (sm:): always visible, full card style
      */}
      {/* Mobile collapsible panel */}
      {isSearchExpanded && (
        <div className="mb-4 sm:hidden rounded-xl border border-slate-100 bg-slate-50/50 p-3">
          <div className="grid gap-2.5">
            <label className="relative block">
              <span className="mb-1 block text-[10px] font-semibold uppercase tracking-wider text-slate-400">Item name</span>
              <Search className="pointer-events-none absolute start-3 bottom-2 size-3.5 text-slate-400" aria-hidden />
              <input
                type="search"
                value={itemName}
                onChange={(e) => setItemName(e.target.value)}
                placeholder="Search..."
                autoComplete="off"
                className="block h-8 w-full rounded-lg border border-slate-200/80 bg-white ps-8 pe-2.5 text-xs outline-none transition placeholder:text-slate-400 focus:border-emerald-500 focus:ring-1 focus:ring-emerald-500/20"
              />
            </label>
            <label className="relative block">
              <span className="mb-1 block text-[10px] font-semibold uppercase tracking-wider text-slate-400">Trade name</span>
              <Search className="pointer-events-none absolute start-3 bottom-2 size-3.5 text-slate-400" aria-hidden />
              <input
                type="search"
                value={tradeName}
                onChange={(e) => setTradeName(e.target.value)}
                placeholder="Search..."
                autoComplete="off"
                className="block h-8 w-full rounded-lg border border-slate-200/80 bg-white ps-8 pe-2.5 text-xs outline-none transition placeholder:text-slate-400 focus:border-emerald-500 focus:ring-1 focus:ring-emerald-500/20"
              />
            </label>
            <label className="relative block">
              <span className="mb-1 block text-[10px] font-semibold uppercase tracking-wider text-slate-400">Barcode</span>
              <Search className="pointer-events-none absolute start-3 bottom-2 size-3.5 text-slate-400" aria-hidden />
              <input
                type="search"
                value={barcode}
                onChange={(e) => setBarcode(e.target.value)}
                placeholder="Barcode..."
                autoComplete="off"
                spellCheck={false}
                className="block h-8 w-full rounded-lg border border-slate-200/80 bg-white ps-8 pe-2.5 text-xs outline-none transition placeholder:text-slate-400 focus:border-emerald-500 focus:ring-1 focus:ring-emerald-500/20"
              />
            </label>
          </div>
        </div>
      )}

      {/* Desktop always-visible filter card */}
      <div className="mb-4 hidden sm:block rounded-2xl border border-slate-200/80 bg-white p-4 shadow-sm">
        <div className="grid gap-3 sm:grid-cols-3">
          <label className="relative block">
            <span className="mb-1.5 block text-xs font-semibold uppercase tracking-wider text-slate-500">Item name</span>
            <Search className="pointer-events-none absolute start-3.5 bottom-3 size-4 text-slate-400" aria-hidden />
            <input
              type="search"
              value={itemName}
              onChange={(e) => setItemName(e.target.value)}
              placeholder="Search..."
              autoComplete="off"
              className="block h-10 w-full rounded-xl border border-slate-200/80 bg-slate-50/70 ps-9 pe-3 text-sm outline-none transition-all placeholder:text-slate-400 focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
            />
          </label>
          <label className="relative block">
            <span className="mb-1.5 block text-xs font-semibold uppercase tracking-wider text-slate-500">Trade name</span>
            <Search className="pointer-events-none absolute start-3.5 bottom-3 size-4 text-slate-400" aria-hidden />
            <input
              type="search"
              value={tradeName}
              onChange={(e) => setTradeName(e.target.value)}
              placeholder="Search..."
              autoComplete="off"
              className="block h-10 w-full rounded-xl border border-slate-200/80 bg-slate-50/70 ps-9 pe-3 text-sm outline-none transition-all placeholder:text-slate-400 focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
            />
          </label>
          <label className="relative block">
            <span className="mb-1.5 block text-xs font-semibold uppercase tracking-wider text-slate-500">Barcode</span>
            <Search className="pointer-events-none absolute start-3.5 bottom-3 size-4 text-slate-400" aria-hidden />
            <input
              type="search"
              value={barcode}
              onChange={(e) => setBarcode(e.target.value)}
              placeholder="Barcode..."
              autoComplete="off"
              spellCheck={false}
              className="block h-10 w-full rounded-xl border border-slate-200/80 bg-slate-50/70 ps-9 pe-3 text-sm outline-none transition-all placeholder:text-slate-400 focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
            />
          </label>
        </div>
      </div>

      {notice && (
        <div role="status" className="mb-4 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-800">
          {notice}
        </div>
      )}

      {status === 'error' ? (
        <div role="alert" className="flex flex-col items-center gap-3 rounded-2xl border border-slate-200 bg-white px-6 py-10 text-sm text-slate-600">
          <p>{current?.error}</p>
          <button
            type="button"
            onClick={() => setReloadToken((n) => n + 1)}
            className="inline-flex items-center gap-2 rounded-lg border border-slate-300 px-3 py-2 font-medium text-slate-700 hover:bg-slate-50"
          >
            <RotateCw className="size-4" aria-hidden /> Retry
          </button>
        </div>
      ) : total === 0 && status === 'success' && !stale ? (
        <div className="rounded-2xl border border-dashed border-slate-300 bg-white px-6 py-14 text-center text-sm text-slate-500">
          <p className="mb-3">
            {debouncedItem || debouncedTrade || debouncedBarcode
              ? 'No products match'
              : 'No products'}
          </p>
          {isManager && !debouncedItem && !debouncedTrade && !debouncedBarcode && (
            <button
              type="button"
              onClick={() => setAddModalOpen(true)}
              className="inline-flex items-center gap-1.5 rounded-lg bg-emerald-600 px-3.5 py-2 text-xs font-semibold text-white hover:bg-emerald-700 transition"
            >
              <Plus className="size-4" /> Add Product
            </button>
          )}
        </div>
      ) : (
        <>
          {/* Mobile View: Vertically Stacked Native Cards */}
          <div className="space-y-3 sm:hidden mb-4">
            {items.length === 0 ? (
              <div className="rounded-2xl border border-dashed border-slate-200 bg-white p-6 text-center text-sm text-slate-500">
                No products found on page {page}.
                <button
                  type="button"
                  onClick={() => setPage(1)}
                  className="ms-1.5 font-semibold text-emerald-700 underline hover:text-emerald-800"
                >
                  Return to page 1
                </button>
              </div>
            ) : (
              items.map((p) => (
                <div key={p.id} className="rounded-2xl border border-slate-100 bg-white p-4 shadow-sm flex flex-col gap-2.5 transition active:bg-slate-50/50">
                  <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0 flex-1">
                      <h3 className="font-semibold text-slate-900 text-sm leading-snug">{p.itemName}</h3>
                      <p className="text-xs text-slate-500 mt-0.5 truncate">
                        {[p.tradeName, p.barcode].filter(Boolean).join(' · ')}
                      </p>
                    </div>
                    <div className="shrink-0">
                      <StockBadge stock={p.stock} productId={p.id} />
                    </div>
                  </div>

                  <div className="flex items-center justify-between pt-2.5 border-t border-slate-100 text-xs">
                    <InlineBonusEdit
                      product={p}
                      onUpdated={handleProductBonusUpdated}
                      variant="card"
                    />
                    {isManager && (
                      <button
                        type="button"
                        onClick={() => setEditingProduct(p)}
                        aria-label={`Edit ${p.itemName}`}
                        className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-2.5 py-1 text-xs font-semibold text-slate-700 hover:bg-slate-50 hover:text-emerald-700 transition shadow-2xs"
                      >
                        <Pencil className="size-3 text-slate-500" aria-hidden />
                        <span>Edit</span>
                      </button>
                    )}
                  </div>
                </div>
              ))
            )}
          </div>

          {/* Desktop View: Clean Crisp White Card Table */}
          <div className="hidden sm:block overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm">
            <div className="w-full overflow-x-auto">
              <table className="min-w-full text-start text-sm">
                <thead className="bg-slate-50 text-xs font-semibold uppercase tracking-wide text-slate-500 border-b border-slate-200">
                  <tr>
                    <th className="px-4 py-3 font-semibold">Item name</th>
                    <th className="px-4 py-3 font-semibold">Trade name</th>
                    <th className="px-4 py-3 font-semibold">Barcode</th>
                    <th className="px-4 py-3 font-semibold">Bonus</th>
                    <th className="px-4 py-3 text-end font-semibold whitespace-nowrap">Stock</th>
                    {isManager && (
                      <th className="px-4 py-3 text-end font-semibold whitespace-nowrap w-16">
                        <span className="sr-only">Actions</span>
                      </th>
                    )}
                  </tr>
                </thead>
                <tbody className={stale || status === 'loading' ? 'opacity-60' : undefined}>
                  {items.length === 0 ? (
                    <tr>
                      <td colSpan={isManager ? 6 : 5} className="px-4 py-12 text-center text-sm text-slate-500">
                        No products found on page {page}.
                        <button
                          type="button"
                          onClick={() => setPage(1)}
                          className="ms-2 font-semibold text-emerald-700 underline hover:text-emerald-800"
                        >
                          Return to page 1
                        </button>
                      </td>
                    </tr>
                  ) : (
                    items.map((p) => (
                      <tr key={p.id} className="border-t border-slate-100 hover:bg-slate-50/50 transition">
                        <td className="px-4 py-3 font-medium text-slate-900">
                          {p.itemName}
                        </td>
                        <td className="px-4 py-3 text-slate-700">{p.tradeName || '—'}</td>
                        <td className="px-4 py-3 font-mono text-xs text-slate-600">{p.barcode || '—'}</td>
                        <td className="px-4 py-3 text-sm text-slate-700">
                          <InlineBonusEdit
                            product={p}
                            onUpdated={handleProductBonusUpdated}
                            variant="table"
                          />
                        </td>
                        <td className="px-4 py-3 text-end whitespace-nowrap">
                          <StockBadge stock={p.stock} productId={p.id} />
                        </td>
                        {isManager && (
                          <td className="px-4 py-3 text-end whitespace-nowrap">
                            <button
                              type="button"
                              onClick={() => setEditingProduct(p)}
                              aria-label={`Edit ${p.itemName}`}
                              title="Edit product"
                              className="inline-flex size-8 items-center justify-center rounded-lg text-slate-400 hover:bg-slate-100 hover:text-slate-700 transition"
                            >
                              <Pencil className="size-3.5" aria-hidden />
                            </button>
                          </td>
                        )}
                      </tr>
                    ))
                  )}
                </tbody>
              </table>
            </div>

            {/* Desktop Pagination Controls */}
            <div className="flex flex-wrap items-center justify-between gap-3 border-t border-slate-200 px-4 py-3 bg-slate-50/40">
              <p className="text-xs text-slate-500">
                Showing <span className="font-semibold text-slate-800">{startItem}</span>–
                <span className="font-semibold text-slate-800">{endItem}</span> of{' '}
                <span className="font-semibold text-slate-800">{total}</span> products
                {status === 'loading' && <Loader2 className="ms-2 inline size-3 animate-spin text-slate-400" />}
              </p>

              <Pagination
                currentPage={page}
                totalPages={totalPages}
                onPageChange={setPage}
                disabled={status === 'loading'}
                className="pt-0"
              />
            </div>
          </div>

          {/* Mobile Pagination Card */}
          <div className="sm:hidden rounded-2xl border border-slate-200/80 bg-white p-3.5 shadow-sm flex flex-col gap-2.5">
            <p className="text-xs text-slate-500 text-center">
              Showing <span className="font-semibold text-slate-800">{startItem}</span>–
              <span className="font-semibold text-slate-800">{endItem}</span> of{' '}
              <span className="font-semibold text-slate-800">{total}</span> products
              {status === 'loading' && <Loader2 className="ms-2 inline size-3 animate-spin text-slate-400" />}
            </p>
            <Pagination
              currentPage={page}
              totalPages={totalPages}
              onPageChange={setPage}
              disabled={status === 'loading'}
              className="pt-0"
            />
          </div>
        </>
      )}

      {/* Add / Edit Product Modal */}
      {isManager && (
        <ProductFormModal
          open={addModalOpen || editingProduct !== null}
          product={editingProduct}
          onClose={() => {
            setAddModalOpen(false)
            setEditingProduct(null)
          }}
          onSaved={(product) => {
            invalidateProductSearchCache()
            const wasEditing = Boolean(editingProduct)
            setAddModalOpen(false)
            setEditingProduct(null)
            setNotice(
              wasEditing
                ? `Product "${product.itemName}" updated.`
                : `Product "${product.itemName}"${product.tradeName ? ` (${product.tradeName})` : ''} successfully created.`,
            )
            setReloadToken((n) => n + 1)
          }}
        />
      )}

      {/* Product Import Modal */}
      {isManager && (
        <ProductImportModal
          open={importOpen}
          onClose={() => setImportOpen(false)}
          onImported={(summary) => {
            invalidateProductSearchCache()
            setNotice(`Imported ${summary.total} rows (${summary.inserted} new, ${summary.updated} updated).`)
            setReloadToken((n) => n + 1)
          }}
        />
      )}
    </>
  )
}

function InlineBonusEdit({
  product,
  onUpdated,
  variant = 'card',
}: {
  product: Product
  onUpdated: (updated: Product) => void
  variant?: 'card' | 'table'
}) {
  const [isEditing, setIsEditing] = useState(false)
  const [value, setValue] = useState(product.bonus ?? '')
  const [isSaving, setIsSaving] = useState(false)
  const isSubmittingRef = useRef(false)
  const inputRef = useRef<HTMLInputElement>(null)

  useEffect(() => {
    if (!isEditing) {
      setValue(product.bonus ?? '')
    }
  }, [product.bonus, isEditing])

  const handleStartEditing = () => {
    setValue(product.bonus ?? '')
    setIsEditing(true)
    isSubmittingRef.current = false
    setTimeout(() => {
      inputRef.current?.focus()
      inputRef.current?.select()
    }, 10)
  }

  const handleSave = async () => {
    if (isSubmittingRef.current) return
    isSubmittingRef.current = true

    const trimmed = value.trim()
    const currentBonus = product.bonus?.trim() ?? ''

    if (trimmed === currentBonus) {
      setIsEditing(false)
      isSubmittingRef.current = false
      return
    }

    setIsSaving(true)
    try {
      const updated = await updateProduct(product.id, {
        bonus: trimmed || null,
        version: product.version,
      })
      invalidateProductSearchCache()
      onUpdated(updated)
      toast.success(
        trimmed
          ? `Bonus set to "${trimmed}" for ${product.itemName}`
          : `Bonus removed for ${product.itemName}`,
      )
      setIsEditing(false)
    } catch (err) {
      toast.error(
        err instanceof ApiError ? err.message : 'Failed to update bonus. Please try again.',
      )
    } finally {
      setIsSaving(false)
      isSubmittingRef.current = false
    }
  }

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Enter') {
      e.preventDefault()
      void handleSave()
    } else if (e.key === 'Escape') {
      e.preventDefault()
      setValue(product.bonus ?? '')
      setIsEditing(false)
      isSubmittingRef.current = false
    }
  }

  if (isEditing) {
    return (
      <div className="inline-flex items-center gap-1" onClick={(e) => e.stopPropagation()}>
        <input
          ref={inputRef}
          type="text"
          value={value}
          disabled={isSaving}
          onChange={(e) => setValue(e.target.value)}
          onBlur={() => void handleSave()}
          onKeyDown={handleKeyDown}
          placeholder="e.g. 10+1"
          className="h-6 w-24 sm:w-28 px-1.5 text-xs font-semibold rounded-md border border-emerald-500 bg-white text-slate-900 shadow-xs focus:outline-none focus:ring-2 focus:ring-emerald-500/20 disabled:opacity-50"
        />
        {isSaving && <Loader2 className="size-3 animate-spin text-emerald-600 shrink-0" />}
      </div>
    )
  }

  if (product.bonus) {
    return (
      <button
        type="button"
        onClick={handleStartEditing}
        title="Click to edit bonus"
        className="inline-flex items-center gap-1 font-medium text-emerald-700 bg-emerald-50 hover:bg-emerald-100 hover:text-emerald-800 px-2 py-0.5 rounded-md transition cursor-pointer border border-emerald-200/50 group text-start select-none"
      >
        <span>{variant === 'card' ? `Bonus: ${product.bonus}` : product.bonus}</span>
        <Pencil className="size-2.5 text-emerald-400 group-hover:text-emerald-700 opacity-0 group-hover:opacity-100 transition-opacity shrink-0" />
      </button>
    )
  }

  return (
    <button
      type="button"
      onClick={handleStartEditing}
      title="Click to set bonus"
      className="text-slate-400 hover:text-emerald-600 hover:underline transition cursor-pointer text-[11px] sm:text-xs select-none"
    >
      {variant === 'card' ? 'No bonus' : '—'}
    </button>
  )
}
