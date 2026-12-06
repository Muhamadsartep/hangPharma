import {
  AlertTriangle,
  ChevronDown,
  Loader2,
  RotateCw,
  Search,
  StickyNote,
  Trash2,
  X,
} from 'lucide-react'
import { useEffect, useMemo, useState, type ReactNode } from 'react'
import { ConfirmModal } from '../components/ConfirmModal'
import { PageHeader } from '../components/PageHeader'
import { Pagination } from '../components/Pagination'
import { toast } from '../components/toast.store'
import { useAuthStore } from '../features/auth/auth.store'
import { MANAGER_ROLES } from '../features/auth/permissions'
import { useHasRole } from '../features/auth/useHasRole'
import { usePermissions } from '../features/auth/usePermissions'
import { OrderQuickSearch } from '../features/order-sheets/OrderQuickSearch'
import {
  deleteOrderSheet,
  listOrderSheets,
  listPendingCreators,
  moveOrderSheetToShortage,
  submitOrderSheetBatch,
  type OrderSheet,
  type OrderSheetCreator,
} from '../features/order-sheets/order-sheets.api'
import { ProductSelector } from '../features/products/ProductSelector'
import { StockBadge } from '../features/products/StockBadge'
import { toggleProductIssue, type Product } from '../features/products/products.api'
import { useStockStore } from '../features/products/stock.store'
import { usePaginationLimit } from '../hooks/usePaginationLimit'
import { ApiError, NetworkError, newIdempotencyKey } from '../lib/api'
import { cn } from '../lib/cn'
import { DECIMAL_15_2, formatDecimal } from '../lib/decimal'

const MAX_LINES = 200

interface DraftLine {
  product: Product
  quantity: string
  bonus: string
  notes?: string
}

const isValidQuantity = (q: string): boolean => DECIMAL_15_2.test(q) && /[1-9]/.test(q)

const incrementQuantity = (q: string): string => {
  const match = /^(0|[1-9]\d*)(\.\d{1,2})?$/.exec(q)
  if (!match?.[1]) return '1'
  return `${(BigInt(match[1]) + 1n).toString()}${match[2] ?? ''}`
}

const formatWhen = (iso: string): string => {
  const date = new Date(iso)
  if (Number.isNaN(date.getTime())) return iso
  return new Intl.DateTimeFormat(undefined, { dateStyle: 'medium', timeStyle: 'short' }).format(date)
}

export default function OrderSheetsPage() {
  const [selectorOpen, setSelectorOpen] = useState(false)
  const [lines, setLines] = useState<DraftLine[]>([])
  const [editingNoteId, setEditingNoteId] = useState<string | null>(null)
  const [submitting, setSubmitting] = useState(false)
  const [unavailable, setUnavailable] = useState<ReadonlySet<string>>(new Set())
  /** Same draft payload => same Idempotency-Key, so a retry after a lost response cannot double-submit. */
  const [attempt, setAttempt] = useState<{ payload: string; key: string } | null>(null)
  const [historyTick, setHistoryTick] = useState(0)

  const [showOnlyIssues, setShowOnlyIssues] = useState(false)
  const flaggedCount = useMemo(() => lines.filter((l) => Boolean(l.product.hasIssue)).length, [lines])
  const displayedLines = useMemo(
    () => (showOnlyIssues ? lines.filter((l) => Boolean(l.product.hasIssue)) : lines),
    [lines, showOnlyIssues],
  )

  // Prevent body scroll and mobile viewport shifting when keyboard opens
  useEffect(() => {
    const originalOverflow = document.body.style.overflow
    const originalOverscroll = document.body.style.overscrollBehavior
    const originalHeight = document.body.style.height

    document.body.style.overflow = 'hidden'
    document.body.style.overscrollBehavior = 'none'
    document.body.style.height = '100dvh'

    return () => {
      document.body.style.overflow = originalOverflow
      document.body.style.overscrollBehavior = originalOverscroll
      document.body.style.height = originalHeight
    }
  }, [])

  const addedIds = useMemo(() => new Set(lines.map((l) => l.product.id)), [lines])
  const allValid = lines.length > 0 && lines.every((l) => isValidQuantity(l.quantity))
  const atCap = lines.length >= MAX_LINES

  const addProduct = (product: Product) => {
    // Reactive & real-time stock update: fetch the most current database stock globally
    useStockStore
      .getState()
      .refreshStock(product.id)
      .then((freshStock) => {
        if (freshStock !== null) {
          setLines((prev) =>
            prev.map((l) =>
              l.product.id === product.id ? { ...l, product: { ...l.product, stock: freshStock } } : l,
            ),
          )
        }
      })

    setLines((prev) => {
      const existing = prev.find((l) => l.product.id === product.id)
      if (existing) {
        return prev.map((l) =>
          l.product.id === product.id ? { ...l, quantity: incrementQuantity(l.quantity) } : l,
        )
      }
      if (prev.length >= MAX_LINES) return prev
      return [...prev, { product, quantity: '1', bonus: product.bonus || '' }]
    })
  }

  const updateQuantity = (productId: string, quantity: string) =>
    setLines((prev) => prev.map((l) => (l.product.id === productId ? { ...l, quantity } : l)))

  const updateBonus = (productId: string, bonus: string) =>
    setLines((prev) => prev.map((l) => (l.product.id === productId ? { ...l, bonus } : l)))

  const updateNotes = (productId: string, notes: string) =>
    setLines((prev) => prev.map((l) => (l.product.id === productId ? { ...l, notes } : l)))

  const handleToggleIssue = async (productId: string, e?: React.MouseEvent) => {
    e?.stopPropagation()
    const target = lines.find((l) => l.product.id === productId)
    const previousState = Boolean(target?.product.hasIssue)
    const nextState = !previousState

    // Optimistically update draft lines
    setLines((prev) =>
      prev.map((l) =>
        l.product.id === productId ? { ...l, product: { ...l.product, hasIssue: nextState } } : l,
      ),
    )

    try {
      const updated = await toggleProductIssue(productId, nextState)
      setLines((prev) =>
        prev.map((l) =>
          l.product.id === productId ? { ...l, product: { ...l.product, hasIssue: updated.hasIssue } } : l,
        ),
      )
      toast.success(
        updated.hasIssue
          ? `Marked issue on ${target?.product.tradeName || target?.product.itemName || 'product'}.`
          : `Cleared issue flag on ${target?.product.tradeName || target?.product.itemName || 'product'}.`,
      )
    } catch (err: unknown) {
      // Rollback on error
      setLines((prev) =>
        prev.map((l) =>
          l.product.id === productId ? { ...l, product: { ...l.product, hasIssue: previousState } } : l,
        ),
      )
      const msg = err instanceof ApiError ? err.message : 'Failed to update product issue.'
      toast.error(msg)
    }
  }

  const removeLine = (productId: string) => {
    setLines((prev) => prev.filter((l) => l.product.id !== productId))
    setEditingNoteId((curr) => (curr === productId ? null : curr))
  }

  const submit = async () => {
    if (!allValid || submitting) return
    const items = lines.map((l) => ({
      productId: l.product.id,
      quantity: l.quantity.trim(),
      ...(l.bonus?.trim() ? { bonus: l.bonus.trim() } : {}),
      ...(l.notes?.trim() ? { notes: l.notes.trim() } : {}),
    }))
    const payload = JSON.stringify(items)
    const current = attempt?.payload === payload ? attempt : { payload, key: newIdempotencyKey() }
    setAttempt(current)
    setSubmitting(true)

    try {
      const result = await submitOrderSheetBatch(items, current.key)
      setLines([])
      setAttempt(null)
      setUnavailable(new Set())
      setHistoryTick((n) => n + 1)

      if (result.kind === 'created') {
        toast.success(`${result.items.length} ${result.items.length === 1 ? 'order line' : 'order lines'} submitted.`)
      } else {
        toast.info('Saved offline. The order will be submitted automatically when you reconnect.')
      }
    } catch (err) {
      if (err instanceof ApiError && err.code === 'PRODUCTS_UNAVAILABLE') {
        const ids = (err.details as { productIds?: unknown } | undefined)?.productIds
        setUnavailable(new Set(Array.isArray(ids) ? ids.filter((id): id is string => typeof id === 'string') : []))
        toast.error('Some products were deleted. Remove the highlighted lines and resubmit.')
      } else if (err instanceof NetworkError) {
        toast.error('Network error and offline sync is unavailable in this browser. Try again.')
      } else {
        toast.error(err instanceof ApiError ? err.message : 'Submission failed.')
      }
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <div className="flex flex-col h-[100dvh] max-h-[100dvh] overflow-hidden">
      <div className="flex-1 overflow-y-auto overscroll-contain pb-28 sm:pb-12 space-y-4">
        <PageHeader
          title="Orders"
          actions={
            <button
              type="button"
              onClick={() => setSelectorOpen(true)}
              disabled={atCap}
              aria-label="Browse catalog"
              className="inline-flex items-center gap-2 rounded-xl border border-slate-300 bg-white px-3 py-2 text-sm font-semibold text-slate-700 hover:bg-slate-50 disabled:opacity-60 transition shadow-2xs"
            >
              <Search className="size-4 shrink-0" aria-hidden />
              <span className="hidden sm:inline">Browse catalog</span>
            </button>
          }
        />

        <div>
          <OrderQuickSearch
            addedIds={addedIds}
            disabled={submitting}
            onAdd={addProduct}
            onToggleIssue={(prod) => void handleToggleIssue(prod.id)}
            extraAction={
              <button
                type="button"
                onClick={() => setShowOnlyIssues((v) => !v)}
                aria-pressed={showOnlyIssues}
                title={showOnlyIssues ? 'Showing only flagged items (Click to show all)' : 'Filter by flagged items'}
                aria-label={`Filter by flagged items (${flaggedCount} flagged)`}
                className={cn(
                  'relative inline-flex size-12 shrink-0 items-center justify-center rounded-xl border transition-all shadow-2xs',
                  showOnlyIssues
                    ? 'border-red-400 bg-red-50 text-red-600 ring-2 ring-red-500/20 shadow-red-100'
                    : 'border-slate-200/80 bg-slate-50/70 text-slate-400 hover:bg-slate-100 hover:text-slate-600',
                )}
              >
                <AlertTriangle
                  className={cn('size-5 transition-transform active:scale-95', showOnlyIssues ? 'fill-red-600 text-red-600' : '')}
                />
                {flaggedCount > 0 && (
                  <span className="absolute -top-1.5 -end-1.5 flex h-5 min-w-5 items-center justify-center rounded-full bg-red-600 px-1 text-[11px] font-bold text-white shadow-xs">
                    {flaggedCount}
                  </span>
                )}
              </button>
            }
          />
        </div>

        {lines.length > 0 && (
          <div className="overflow-hidden rounded-2xl border border-slate-200/80 bg-white shadow-sm">
            {showOnlyIssues && displayedLines.length === 0 ? (
              <div className="p-8 text-center space-y-2">
                <AlertTriangle className="size-8 text-amber-500 mx-auto" />
                <p className="text-sm font-semibold text-slate-800">No flagged items in your order</p>
                <p className="text-xs text-slate-500">
                  None of the {lines.length} items currently in your draft order have an active issue flag.
                </p>
                <button
                  type="button"
                  onClick={() => setShowOnlyIssues(false)}
                  className="mt-2 inline-flex items-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 shadow-2xs transition"
                >
                  Show all {lines.length} {lines.length === 1 ? 'line' : 'lines'}
                </button>
              </div>
            ) : (
              <ul className="divide-y divide-slate-100">
                {displayedLines.map((line) => {
                  const invalid = !isValidQuantity(line.quantity)
                  const gone = unavailable.has(line.product.id)
                  const isEditingNote = editingNoteId === line.product.id
                  const hasIssue = Boolean(line.product.hasIssue)

                  return (
                    <li
                      key={line.product.id}
                      className={cn(
                        'p-3.5 sm:p-4 transition-all',
                        hasIssue
                          ? 'bg-red-50/40 border-l-4 border-l-red-500'
                          : 'hover:bg-slate-50/40',
                        gone && 'bg-red-50',
                      )}
                    >
                      <div className="flex flex-col sm:flex-row sm:items-center gap-2 sm:gap-3">
                        <div className="flex items-start justify-between gap-3 min-w-0 flex-1">
                          <div className="min-w-0 flex-1">
                            <div className="flex items-center gap-2">
                              <p className={cn('font-bold text-sm', hasIssue ? 'text-red-950' : 'text-slate-900')}>
                                {line.product.tradeName || line.product.itemName}
                              </p>
                              {hasIssue && (
                                <span className="inline-flex items-center gap-1 rounded-md bg-red-100 px-1.5 py-0.5 text-[10px] font-bold text-red-700 uppercase tracking-wider">
                                  <AlertTriangle className="size-3" /> Flagged
                                </span>
                              )}
                            </div>
                            {line.product.tradeName && (
                              <p className="truncate text-xs text-slate-500">{line.product.itemName}</p>
                            )}
                          </div>

                          {/* Flag / Warning Toggle in top right corner of item card */}
                          <button
                            type="button"
                            onClick={(e) => void handleToggleIssue(line.product.id, e)}
                            title={hasIssue ? 'Flagged issue (Click to unflag)' : 'Flag product issue'}
                            aria-label={hasIssue ? 'Remove issue flag' : 'Flag product issue'}
                            aria-pressed={hasIssue}
                            className={cn(
                              'inline-flex items-center justify-center size-8 rounded-lg transition-all shrink-0',
                              hasIssue
                                ? 'bg-red-100 text-red-600 hover:bg-red-200 border border-red-300 shadow-2xs'
                                : 'text-slate-300 hover:text-red-500 hover:bg-red-50 border border-transparent',
                            )}
                          >
                            <AlertTriangle
                              className={cn(
                                'size-4 transition-transform active:scale-90',
                                hasIssue ? 'fill-red-600 text-red-600' : 'text-slate-300 hover:text-red-500',
                              )}
                            />
                          </button>
                        </div>

                        <div className="flex items-center justify-between sm:justify-end gap-2 shrink-0 pt-1 sm:pt-0 border-t border-slate-50 sm:border-0">
                          <div className="flex items-center gap-2">
                            <div className="relative">
                              <label className="sr-only" htmlFor={`bonus-${line.product.id}`}>
                                Bonus for {line.product.itemName}
                              </label>
                              <input
                                id={`bonus-${line.product.id}`}
                                type="text"
                                autoComplete="off"
                                value={line.bonus}
                                onChange={(e) => updateBonus(line.product.id, e.target.value)}
                                placeholder="Bonus"
                                title={`Bonus for ${line.product.itemName}`}
                                className="h-9 sm:h-10 w-20 sm:w-24 rounded-xl border border-amber-300 bg-amber-50/80 px-2.5 text-center text-[16px] sm:text-sm font-bold text-amber-900 placeholder-amber-400 outline-none transition focus:bg-white focus:border-amber-500 focus:ring-2 focus:ring-amber-500/20 shadow-2xs"
                              />
                            </div>
                            <StockBadge stock={line.product.stock} productId={line.product.id} />
                          </div>
                          <div className="flex items-center gap-1.5 sm:gap-2">
                            <label className="sr-only" htmlFor={`qty-${line.product.id}`}>
                              Quantity for {line.product.itemName}
                            </label>
                            <input
                              id={`qty-${line.product.id}`}
                              inputMode="decimal"
                              autoComplete="off"
                              value={line.quantity}
                              onChange={(e) => updateQuantity(line.product.id, e.target.value)}
                              aria-invalid={invalid || undefined}
                              className={cn(
                                'h-9 sm:h-10 w-20 sm:w-24 rounded-xl border bg-slate-50/80 px-2.5 sm:px-3 text-end text-[16px] sm:text-sm font-semibold tabular-nums outline-none transition focus:bg-white focus:ring-2',
                                invalid
                                  ? 'border-red-400 focus:ring-red-500/20'
                                  : 'border-slate-200 focus:border-emerald-500 focus:ring-emerald-500/20',
                              )}
                            />
                            <button
                              type="button"
                              onClick={() => setEditingNoteId((curr) => (curr === line.product.id ? null : line.product.id))}
                              aria-label={line.notes ? `Edit note for ${line.product.itemName}` : `Add note for ${line.product.itemName}`}
                              title={line.notes ? `Note: ${line.notes}` : 'Add note'}
                              className={cn(
                                'inline-flex size-9 sm:size-10 items-center justify-center rounded-xl transition shrink-0',
                                line.notes
                                  ? 'bg-emerald-50 text-emerald-700 hover:bg-emerald-100 ring-1 ring-emerald-600/20'
                                  : 'border border-slate-200 text-slate-400 hover:bg-slate-100 hover:text-slate-600',
                              )}
                            >
                              <StickyNote className="size-4" aria-hidden />
                            </button>
                            <button
                              type="button"
                              onClick={() => removeLine(line.product.id)}
                              aria-label={`Remove ${line.product.itemName}`}
                              className="inline-flex size-9 sm:size-10 items-center justify-center rounded-xl border border-slate-200 text-slate-400 hover:bg-red-50 hover:text-red-600 hover:border-red-200 transition shrink-0"
                            >
                              <Trash2 className="size-4" aria-hidden />
                            </button>
                          </div>
                        </div>
                      </div>

                      {isEditingNote ? (
                        <div className="mt-2.5 flex items-center gap-2 pt-2 border-t border-slate-100">
                          <input
                            type="text"
                            autoFocus
                            placeholder="Add note..."
                            value={line.notes ?? ''}
                            onChange={(e) => updateNotes(line.product.id, e.target.value)}
                            onKeyDown={(e) => {
                              if (e.key === 'Enter') setEditingNoteId(null)
                              if (e.key === 'Escape') setEditingNoteId(null)
                            }}
                            className="h-9 flex-1 rounded-xl border border-slate-200 bg-slate-50 px-3 text-[16px] sm:text-xs text-slate-900 placeholder-slate-400 outline-none focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 transition"
                          />
                          <button
                            type="button"
                            onClick={() => setEditingNoteId(null)}
                            className="h-9 rounded-xl bg-emerald-600 px-3.5 text-xs font-semibold text-white hover:bg-emerald-700 transition shrink-0"
                          >
                            Done
                          </button>
                        </div>
                      ) : line.notes ? (
                        <div
                          onClick={() => setEditingNoteId(line.product.id)}
                          className="mt-1.5 flex items-center gap-1.5 cursor-pointer group"
                          title="Click to edit note"
                        >
                          <span className="text-[11px] font-semibold text-emerald-800 bg-emerald-50 px-1.5 py-0.5 rounded-md">Note</span>
                          <p className="text-xs text-slate-600 italic truncate group-hover:text-slate-900 transition">
                            {line.notes}
                          </p>
                        </div>
                      ) : null}
                    </li>
                  )
                })}
              </ul>
            )}
            <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 border-t border-slate-200 bg-slate-50/60 p-3.5 sm:p-4">
              <span className="text-sm text-slate-600">
                {displayedLines.length} {displayedLines.length === 1 ? 'line' : 'lines'}
                {showOnlyIssues ? ` (showing only ${displayedLines.length} flagged of ${lines.length} total)` : ''}
                {atCap ? ' · maximum reached' : ''}
              </span>
              <button
                type="button"
                onClick={() => void submit()}
                disabled={!allValid || submitting}
                className="w-full sm:w-auto inline-flex h-11 sm:h-10 items-center justify-center gap-2 rounded-xl bg-emerald-600 px-5 text-sm font-semibold text-white hover:bg-emerald-700 disabled:opacity-60 transition shadow-xs"
              >
                {submitting && <Loader2 className="size-4 animate-spin" aria-hidden />}
                Submit order
              </button>
            </div>
          </div>
        )}

        <OrderHistory reloadToken={historyTick} />

        <ProductSelector open={selectorOpen} onClose={() => setSelectorOpen(false)} onSelect={addProduct} />
      </div>
    </div>
  )
}

function orderHistoryError(err: unknown): string {
  return err instanceof NetworkError
    ? 'Offline: order history needs a connection.'
    : err instanceof ApiError
      ? err.message
      : 'Could not load orders.'
}

function OrderHistory({ reloadToken }: { reloadToken: number }) {
  const currentUser = useAuthStore((s) => s.user)
  const isManager = useHasRole(MANAGER_ROLES)
  const { hasPermission } = usePermissions()
  const [open, setOpen] = useState(false)
  const [createdBy, setCreatedBy] = useState('')
  const limit = usePaginationLimit()
  const [page, setPage] = useState(1)
  const [retryToken, setRetryToken] = useState(0)

  // Reset page when createdBy, limit, or reloadToken changes
  const historyKey = `${reloadToken}:${limit}:${createdBy}`
  const [lastHistoryKey, setLastHistoryKey] = useState(historyKey)
  if (lastHistoryKey !== historyKey) {
    setLastHistoryKey(historyKey)
    setPage(1)
  }

  const requestKey = JSON.stringify([historyKey, retryToken, page])
  const [settled, setSettled] = useState<{
    key: string
    items: OrderSheet[]
    total: number
    totalPages: number
    error: string | null
  } | null>(null)
  const current = settled?.key === requestKey ? settled : null
  const items = current?.items ?? settled?.items ?? []
  const total = current?.total ?? settled?.total ?? 0
  const totalPages = current?.totalPages ?? settled?.totalPages ?? (total > 0 ? Math.ceil(total / limit) : 1)
  const status: 'loading' | 'success' | 'error' = current == null ? 'loading' : current.error ? 'error' : 'success'

  const [creators, setCreators] = useState<OrderSheetCreator[]>([])
  const [creatorsToken, setCreatorsToken] = useState(0)

  const [searchQuery, setSearchQuery] = useState('')

  // Filter list strictly by Item Name or Treatment Name (tradeName)
  const filteredItems = useMemo(() => {
    const q = searchQuery.trim().toLowerCase()
    if (!q) return items
    return items.filter((row) => {
      const matchItem = row.productItemName?.toLowerCase().includes(q)
      const matchTrade = row.productTradeName?.toLowerCase().includes(q)
      return Boolean(matchItem || matchTrade)
    })
  }, [items, searchQuery])

  // Move to shortage confirmation state
  const [rowToMove, setRowToMove] = useState<OrderSheet | null>(null)
  const [movingId, setMovingId] = useState<string | null>(null)

  // Delete confirmation state
  const [rowToDelete, setRowToDelete] = useState<OrderSheet | null>(null)
  const [deletingId, setDeletingId] = useState<string | null>(null)

  useEffect(() => {
    if (!open) return
    const controller = new AbortController()
    const key = requestKey
    listOrderSheets({
      page,
      limit,
      status: 'pending',
      createdBy: createdBy || undefined,
      signal: controller.signal,
    })
      .then((res) =>
        setSettled({
          key,
          items: res.items,
          total: res.meta?.total ?? res.total ?? 0,
          totalPages: res.meta?.totalPages ?? res.totalPages ?? 1,
          error: null,
        }),
      )
      .catch((err: unknown) => {
        if (controller.signal.aborted) return
        setSettled({ key, items: [], total: 0, totalPages: 1, error: orderHistoryError(err) })
      })
    return () => controller.abort()
  }, [open, requestKey, page, limit, createdBy])

  useEffect(() => {
    if (!open || !isManager) return
    const controller = new AbortController()
    listPendingCreators(controller.signal)
      .then(setCreators)
      .catch(() => {
        if (!controller.signal.aborted) setCreators([])
      })
    return () => controller.abort()
  }, [open, isManager, reloadToken, creatorsToken])

  const changeCreator = (value: string) => {
    setCreatedBy(value)
    setRowToMove(null)
    setRowToDelete(null)
  }

  const moveToShortage = async (row: OrderSheet) => {
    setMovingId(row.id)
    try {
      await moveOrderSheetToShortage(row)
      setRetryToken((n) => n + 1)
      setCreatorsToken((n) => n + 1)
      toast.success('Moved line to shortage list.')
    } catch (err) {
      toast.error(err instanceof ApiError ? err.message : orderHistoryError(err))
      if (err instanceof ApiError && err.status === 409) setRetryToken((n) => n + 1)
    } finally {
      setMovingId(null)
      setRowToMove(null)
    }
  }

  const handleDelete = async (row: OrderSheet) => {
    setDeletingId(row.id)
    try {
      await deleteOrderSheet(row.id, row.version)
      setRetryToken((n) => n + 1)
      setCreatorsToken((n) => n + 1)
      toast.success('Order line deleted.')
    } catch (err) {
      toast.error(err instanceof ApiError ? err.message : orderHistoryError(err))
      if (err instanceof ApiError && err.status === 409) setRetryToken((n) => n + 1)
    } finally {
      setDeletingId(null)
      setRowToDelete(null)
    }
  }

  return (
    <section className="mt-8 rounded-2xl border border-slate-200/80 bg-white shadow-sm">
      <button
        type="button"
        onClick={() => setOpen((v) => !v)}
        aria-expanded={open}
        aria-controls="submitted-orders-panel"
        className="flex w-full items-center justify-between gap-3 rounded-2xl px-4 py-3.5 text-start hover:bg-slate-50/80 transition"
      >
        <span className="block text-sm font-semibold text-slate-900">Submitted orders</span>
        <ChevronDown
          className={cn('size-4 text-slate-400 transition-transform duration-200', open && 'rotate-180')}
          aria-hidden
        />
      </button>

      {open && (
        <div id="submitted-orders-panel" className="border-t border-slate-100 p-3 sm:p-4 space-y-3">
          <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-2.5">
            <div className="relative flex-1">
              <Search className="pointer-events-none absolute start-3 top-1/2 size-4 -translate-y-1/2 text-slate-400" aria-hidden />
              <input
                type="search"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                placeholder="Search by item name or treatment name..."
                className="block h-10 w-full rounded-xl border border-slate-200 bg-slate-50/70 ps-9 pe-9 text-[16px] sm:text-sm text-slate-900 placeholder:text-slate-400 outline-none transition focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
              />
              {searchQuery && (
                <button
                  type="button"
                  onClick={() => setSearchQuery('')}
                  className="absolute end-2.5 top-1/2 -translate-y-1/2 p-1 text-slate-400 hover:text-slate-600 rounded-lg transition"
                  aria-label="Clear search"
                >
                  <X className="size-3.5" aria-hidden />
                </button>
              )}
            </div>

            {isManager && (creators.length > 0 || createdBy) && (
              <div className="shrink-0 flex items-center">
                <label className="sr-only" htmlFor="orders-created-by">
                  Created by
                </label>
                <select
                  id="orders-created-by"
                  value={createdBy}
                  onChange={(e) => changeCreator(e.target.value)}
                  className="h-10 rounded-xl border border-slate-200 bg-slate-50 px-3 text-[16px] sm:text-xs text-slate-700 outline-none focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 transition"
                >
                  <option value="">All users</option>
                  {creators.map((c) => (
                    <option key={c.id} value={c.id}>
                      {c.email}
                    </option>
                  ))}
                </select>
              </div>
            )}
          </div>

          <OrderHistoryBody
            status={status}
            error={current?.error ?? null}
            items={filteredItems}
            searchQuery={searchQuery}
            onClearSearch={() => setSearchQuery('')}
            onRetry={() => setRetryToken((n) => n + 1)}
            renderAction={(row) => {
              const isOwnOrder = currentUser?.id === row.createdBy.id
              const canDelete = hasPermission('DELETE_RECORDS') && (isOwnOrder || isManager)
              const isBusy = movingId === row.id || deletingId === row.id

              return (
                <div className="inline-flex items-center gap-1.5 justify-end">
                  {isManager && (
                    <button
                      type="button"
                      disabled={isBusy}
                      onClick={() => setRowToMove(row)}
                      className="rounded-md px-2 py-1 text-xs font-medium text-slate-500 hover:bg-amber-50 hover:text-amber-800 disabled:opacity-40 transition"
                    >
                      {movingId === row.id ? (
                        <Loader2 className="size-3.5 animate-spin text-slate-400" />
                      ) : (
                        'Shortage'
                      )}
                    </button>
                  )}

                  {canDelete && (
                    <button
                      type="button"
                      disabled={isBusy}
                      onClick={() => setRowToDelete(row)}
                      className="rounded-md p-1.5 text-slate-400 hover:bg-red-50 hover:text-red-600 disabled:opacity-40 transition"
                      title="Delete order line"
                      aria-label="Delete order line"
                    >
                      {deletingId === row.id ? (
                        <Loader2 className="size-3.5 animate-spin text-red-500" />
                      ) : (
                        <Trash2 className="size-3.5" aria-hidden />
                      )}
                    </button>
                  )}
                </div>
              )
            }}
          />

          {items.length > 0 && (
            <div className="border-t border-slate-100 pt-3 mt-3">
              <Pagination
                currentPage={page}
                totalPages={totalPages}
                onPageChange={setPage}
                disabled={status === 'loading'}
                className="pt-0"
              />
            </div>
          )}
        </div>
      )}

      {/* Move to Shortage Confirmation */}
      <ConfirmModal
        open={Boolean(rowToMove)}
        title="Move to Shortage List?"
        description={
          rowToMove ? (
            <>
              Move <span className="font-semibold text-slate-900">{rowToMove.productTradeName || rowToMove.productItemName}</span> (Qty: {formatDecimal(rowToMove.quantity)}) to the shortage list? A purchase request will be created and this line will be removed from pending orders.
            </>
          ) : undefined
        }
        confirmText="Move to Shortage"
        variant="warning"
        busy={Boolean(rowToMove && movingId === rowToMove.id)}
        onClose={() => setRowToMove(null)}
        onConfirm={async () => {
          if (rowToMove) {
            await moveToShortage(rowToMove)
          }
        }}
      />

      {/* Delete Order Line Confirmation */}
      <ConfirmModal
        open={Boolean(rowToDelete)}
        title="Delete Order Line?"
        description={
          rowToDelete ? (
            <>
              Are you sure you want to delete the pending order for <span className="font-semibold text-slate-900">{rowToDelete.productTradeName || rowToDelete.productItemName}</span>? This action cannot be undone.
            </>
          ) : undefined
        }
        confirmText="Delete Line"
        variant="danger"
        busy={Boolean(rowToDelete && deletingId === rowToDelete.id)}
        onClose={() => setRowToDelete(null)}
        onConfirm={async () => {
          if (rowToDelete) {
            await handleDelete(rowToDelete)
          }
        }}
      />
    </section>
  )
}

function OrderHistoryBody({
  status,
  error,
  items,
  searchQuery,
  onClearSearch,
  onRetry,
  renderAction,
}: {
  status: 'loading' | 'success' | 'error'
  error: string | null
  items: OrderSheet[]
  searchQuery?: string
  onClearSearch?: () => void
  onRetry: () => void
  renderAction?: (row: OrderSheet) => ReactNode
}) {
  if (status === 'loading' && items.length === 0) {
    return (
      <div className="flex justify-center py-8 text-slate-400">
        <Loader2 className="size-5 animate-spin" aria-label="Loading" />
      </div>
    )
  }
  if (status === 'error') {
    return (
      <div role="alert" className="flex flex-col items-center gap-3 py-8 text-sm text-slate-600">
        <p>{error}</p>
        <button
          type="button"
          onClick={onRetry}
          className="inline-flex items-center gap-2 rounded-lg border border-slate-300 px-3 py-2 font-medium text-slate-700 hover:bg-slate-50 transition"
        >
          <RotateCw className="size-4" aria-hidden /> Retry
        </button>
      </div>
    )
  }
  if (items.length === 0) {
    if (searchQuery) {
      return (
        <div className="py-8 text-center space-y-2">
          <p className="text-sm text-slate-500">No orders match "{searchQuery}" in item or treatment name.</p>
          {onClearSearch && (
            <button
              type="button"
              onClick={onClearSearch}
              className="text-xs font-semibold text-emerald-600 hover:text-emerald-700 underline"
            >
              Clear filter
            </button>
          )}
        </div>
      )
    }
    return <p className="py-8 text-center text-sm text-slate-500">No pending orders</p>
  }
  return (
    <div className={cn('space-y-3 transition-opacity', status === 'loading' && 'opacity-60')}>
      {/* Mobile view: native card list */}
      <div className="space-y-2.5 sm:hidden">
        {items.map((row) => (
          <div key={row.id} className="rounded-2xl border border-slate-100 bg-white p-3.5 shadow-sm space-y-2">
            <div className="flex items-start justify-between gap-2">
              <div className="min-w-0 flex-1">
                <p className="font-bold text-sm text-slate-900 leading-snug">
                  {row.productTradeName || row.productItemName}
                </p>
                <p className="text-xs text-slate-500 truncate">
                  {[row.productTradeName ? row.productItemName : null, row.productBarcode].filter(Boolean).join(' · ')}
                </p>
              </div>
              <span className="text-[11px] text-slate-400 whitespace-nowrap">{formatWhen(row.createdAt)}</span>
            </div>

            {row.notes && (
              <div className="rounded-lg bg-slate-50 px-2.5 py-1.5 text-xs text-slate-600 italic">
                <span className="font-medium text-slate-600 not-italic">Note:</span> {row.notes}
              </div>
            )}

            <div className="flex items-center justify-between text-xs pt-1 border-t border-slate-100">
              <div className="flex items-center gap-1.5 text-slate-500">
                <span>By:</span>
                <span className="font-medium text-slate-700">{row.createdBy.email.split('@')[0]}</span>
              </div>
              <div className="flex items-center gap-1">
                <span className="text-slate-400">Qty:</span>
                <span className="font-bold text-slate-900 tabular-nums">{formatDecimal(row.quantity)}</span>
              </div>
            </div>

            {renderAction && (
              <div className="pt-1.5 border-t border-slate-50 flex items-center justify-end">
                {renderAction(row)}
              </div>
            )}
          </div>
        ))}
      </div>

      {/* Desktop view: structured table */}
      <div className="hidden sm:block w-full overflow-x-auto rounded-xl border border-slate-100">
        <table className="min-w-full text-sm">
          <thead className="bg-slate-50 text-xs font-medium text-slate-500">
            <tr>
              <th className="px-3 sm:px-4 py-2.5 text-start font-medium">Product</th>
              <th className="px-3 sm:px-4 py-2.5 text-end font-medium">Qty</th>
              <th className="hidden sm:table-cell px-4 py-2.5 text-start font-medium">Created by</th>
              <th className="hidden sm:table-cell px-4 py-2.5 text-start font-medium">Date</th>
              {renderAction && (
                <th className="px-3 sm:px-4 py-2.5 text-end font-medium">
                  <span className="sr-only">Actions</span>
                </th>
              )}
            </tr>
          </thead>
          <tbody>
            {items.map((row) => (
              <tr key={row.id} className="border-t border-slate-100 hover:bg-slate-50/50 transition">
                <td className="px-3 sm:px-4 py-2.5">
                  <p className="font-bold text-slate-900 text-sm leading-snug">
                    {row.productTradeName || row.productItemName}
                  </p>
                  <p className="text-xs text-slate-500 truncate">
                    {[row.productTradeName ? row.productItemName : null, row.productBarcode].filter(Boolean).join(' · ')}
                  </p>
                  {row.notes && (
                    <p className="mt-0.5 text-xs text-slate-500 italic truncate">
                      <span className="font-medium text-slate-600 not-italic">Note:</span> {row.notes}
                    </p>
                  )}
                  <div className="mt-1 flex flex-wrap items-center gap-1.5 text-[11px] text-slate-400 sm:hidden">
                    <span>{row.createdBy.email.split('@')[0]}</span>
                    <span>·</span>
                    <span>{formatWhen(row.createdAt)}</span>
                  </div>
                </td>
                <td className="px-3 sm:px-4 py-2.5 text-end tabular-nums font-semibold text-slate-900 whitespace-nowrap">
                  {formatDecimal(row.quantity)}
                </td>
                <td className="hidden sm:table-cell px-4 py-2.5">
                  <p className="text-slate-900 text-xs font-medium">{row.createdBy.email}</p>
                  <span className="inline-flex rounded-full bg-slate-100 px-1.5 py-0.2 text-[10px] font-medium text-slate-600">
                    {row.createdBy.role}
                  </span>
                </td>
                <td className="hidden sm:table-cell whitespace-nowrap px-4 py-2.5 text-xs text-slate-600">{formatWhen(row.createdAt)}</td>
                {renderAction && <td className="px-3 sm:px-4 py-2.5 text-end whitespace-nowrap">{renderAction(row)}</td>}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
