import {
  Building2,
  Calendar,
  ChevronDown,
  Clock,
  Eye,
  FileDown,
  History,
  Loader2,
  PackageCheck,
  Plus,
  RotateCw,
  X,
  XCircle,
} from 'lucide-react'
import { useEffect, useMemo, useState } from 'react'
import { Modal } from '../components/Modal'
import { PageHeader } from '../components/PageHeader'
import { Pagination } from '../components/Pagination'
import { toast } from '../components/toast.store'
import { AssignSupplierModal } from '../features/procurement/AssignSupplierModal'
import { PurchaseOrderDetailsModal } from '../features/procurement/PurchaseOrderDetailsModal'
import { ReceivePOModal } from '../features/procurement/ReceivePOModal'
import {
  cancelPurchaseRequest,
  createPurchaseOrder,
  getPurchaseOrder,
  listPurchaseOrders,
  listPurchaseRequests,
  type POStatus,
  type PurchaseOrder,
  type PurchaseOrderDetail,
  type PurchaseRequest,
} from '../features/procurement/procurement.api'
import { useProcurementStore } from '../features/procurement/procurement.store'
import { downloadPurchaseOrderPdf } from '../features/procurement/purchase-order-pdf'
import { SupplierCard } from '../features/procurement/SupplierCard'
import { printSupplierOrderSheet } from '../features/procurement/supplier-print'
import { StockBadge } from '../features/products/StockBadge'
import { SupplierForm } from '../features/suppliers/SupplierForm'
import { listSuppliers, type Supplier } from '../features/suppliers/suppliers.api'
import { usePaginationLimit } from '../hooks/usePaginationLimit'
import { ApiError, NetworkError, newIdempotencyKey } from '../lib/api'
import { cn } from '../lib/cn'
import { formatDecimal } from '../lib/decimal'

interface Paged<T> {
  key: number
  items: T[]
  total?: number
  page?: number
  limit?: number
  totalPages?: number
  cursor: string | null
  error: string | null
}

const errorText = (err: unknown, fallback: string): string =>
  err instanceof NetworkError ? 'Offline: this action needs a connection.' : err instanceof ApiError ? err.message : fallback

const formatWhen = (iso: string): string => {
  const d = new Date(iso)
  return Number.isNaN(d.getTime())
    ? iso
    : new Intl.DateTimeFormat(undefined, { dateStyle: 'medium', timeStyle: 'short' }).format(d)
}

const toYmd = (date: Date): string => {
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${year}-${month}-${day}`
}

function POStatusBadge({ status }: { status: POStatus }) {
  if (status === 'COMPLETED') {
    return (
      <span className="inline-flex items-center gap-1 rounded-full bg-emerald-100 px-2 py-0.5 text-[11px] font-semibold text-emerald-800">
        <PackageCheck className="size-3" aria-hidden />
        Completed
      </span>
    )
  }
  if (status === 'PARTIAL') {
    return (
      <span className="inline-flex items-center gap-1 rounded-full bg-sky-100 px-2 py-0.5 text-[11px] font-semibold text-sky-800">
        <Clock className="size-3" aria-hidden />
        Partial
      </span>
    )
  }
  return (
    <span className="inline-flex items-center gap-1 rounded-full bg-amber-100 px-2 py-0.5 text-[11px] font-semibold text-amber-800">
      <Clock className="size-3" aria-hidden />
      Pending
    </span>
  )
}

export default function ProcurementPage() {
  const [reloadToken, setReloadToken] = useState(0)
  const [requests, setRequests] = useState<Paged<PurchaseRequest> | null>(null)
  const [orders, setOrders] = useState<Paged<PurchaseOrder> | null>(null)
  const [suppliers, setSuppliers] = useState<{ key: number; items: Supplier[] } | null>(null)
  const [supplierFormOpen, setSupplierFormOpen] = useState(false)
  const [supplierToken, setSupplierToken] = useState(0)
  const [busyId, setBusyId] = useState<string | null>(null)
  const [submittingSupplierId, setSubmittingSupplierId] = useState<string | null>(null)
  const [loadingMore, setLoadingMore] = useState<'requests' | 'orders' | null>(null)
  const [receivingPoId, setReceivingPoId] = useState<string | null>(null)

  // Shortages triage & assignment
  const [assigningRequest, setAssigningRequest] = useState<PurchaseRequest | null>(null)
  const [shortageFilter, setShortageFilter] = useState<'unassigned' | 'all'>('unassigned')
  const [shortagesOpen, setShortagesOpen] = useState(false)
  const [shortageStartDate, setShortageStartDate] = useState('')
  const [shortageEndDate, setShortageEndDate] = useState('')
  const [shortagePreset, setShortagePreset] = useState<'today' | '7days' | '30days' | null>(null)

  // Purchase Orders History Accordion & Filters (Hidden by default)
  const [poHistoryOpen, setPoHistoryOpen] = useState(false)
  const [poTab, setPoTab] = useState<'PENDING' | 'COMPLETED'>('PENDING')
  const [poStartDate, setPoStartDate] = useState(() => toYmd(new Date()))
  const [poEndDate, setPoEndDate] = useState(() => toYmd(new Date()))
  const [poPreset, setPoPreset] = useState<'today' | '7days' | '30days' | null>('today')
  const [viewingPoId, setViewingPoId] = useState<string | null>(null)
  const poLimit = usePaginationLimit()
  const [poPage, setPoPage] = useState(1)

  // Reset PO page when filters or responsive limit change
  const poFilterKey = `${poLimit}:${poTab}:${poStartDate}:${poEndDate}`
  const [lastPoFilterKey, setLastPoFilterKey] = useState(poFilterKey)
  if (lastPoFilterKey !== poFilterKey) {
    setLastPoFilterKey(poFilterKey)
    setPoPage(1)
  }

  // Global procurement allocations store
  const assignments = useProcurementStore((s) => s.assignments)
  const supplierNotes = useProcurementStore((s) => s.supplierNotes)
  const assignSupplier = useProcurementStore((s) => s.assignSupplier)
  const unassignSupplier = useProcurementStore((s) => s.unassignSupplier)
  const setSupplierNote = useProcurementStore((s) => s.setSupplierNote)
  const clearSupplier = useProcurementStore((s) => s.clearSupplier)
  const pruneMissing = useProcurementStore((s) => s.pruneMissing)

  const currentRequests = requests?.key === reloadToken ? requests : null
  const pending = useMemo(() => currentRequests?.items ?? requests?.items ?? [], [currentRequests, requests])
  const requestsStatus: 'loading' | 'success' | 'error' = currentRequests == null ? 'loading' : currentRequests.error ? 'error' : 'success'

  const currentOrders = orders?.key === reloadToken ? orders : null
  const poList = useMemo(() => currentOrders?.items ?? orders?.items ?? [], [currentOrders, orders])
  const ordersStatus: 'loading' | 'success' | 'error' =
    currentOrders == null ? 'loading' : currentOrders.error ? 'error' : 'success'
  const supplierList = useMemo(() => suppliers?.items ?? [], [suppliers])

  const supplierMap = useMemo(() => {
    const map = new Map<string, Supplier>()
    for (const s of supplierList) {
      map.set(s.id, s)
    }
    return map
  }, [supplierList])

  // Automatically prune assignments for requests that are no longer pending
  useEffect(() => {
    if (requestsStatus === 'success') {
      const activeIds = new Set(pending.map((r) => r.id))
      pruneMissing(activeIds)
    }
  }, [pending, requestsStatus, pruneMissing])

  useEffect(() => {
    const controller = new AbortController()
    const key = reloadToken
    listPurchaseRequests({
      status: 'Pending',
      limit: 100,
      from: shortageStartDate || undefined,
      to: shortageEndDate || undefined,
      signal: controller.signal,
    })
      .then((page) => setRequests({ key, items: page.items, cursor: page.nextCursor, error: null }))
      .catch((err: unknown) => {
        if (controller.signal.aborted) return
        setRequests({ key, items: [], cursor: null, error: errorText(err, 'Could not load pending requests.') })
      })
    return () => controller.abort()
  }, [reloadToken, shortageStartDate, shortageEndDate])

  useEffect(() => {
    const controller = new AbortController()
    const key = reloadToken
    listPurchaseOrders({
      page: poPage,
      limit: poLimit,
      tab: poTab,
      from: poStartDate || undefined,
      to: poEndDate || undefined,
      signal: controller.signal,
    })
      .then((page) =>
        setOrders({
          key,
          items: page.items,
          total: page.meta?.total ?? page.total ?? 0,
          page: page.meta?.page ?? page.page ?? 1,
          limit: page.meta?.limit ?? page.limit ?? poLimit,
          totalPages: page.meta?.totalPages ?? page.totalPages ?? 1,
          cursor: page.nextCursor,
          error: null,
        }),
      )
      .catch((err: unknown) => {
        if (controller.signal.aborted) return
        setOrders({
          key,
          items: [],
          total: 0,
          page: poPage,
          limit: poLimit,
          totalPages: 1,
          cursor: null,
          error: errorText(err, 'Could not load purchase orders.'),
        })
      })
    return () => controller.abort()
  }, [reloadToken, poPage, poLimit, poTab, poStartDate, poEndDate])

  useEffect(() => {
    const controller = new AbortController()
    const key = supplierToken
    listSuppliers({ limit: 100, signal: controller.signal })
      .then((page) => setSuppliers({ key, items: page.items }))
      .catch((err: unknown) => {
        if (controller.signal.aborted) return
        toast.error(errorText(err, 'Could not load suppliers.'))
      })
    return () => controller.abort()
  }, [supplierToken])

  // Group pending items by assigned supplier
  const supplierGroups = useMemo(() => {
    const groups = new Map<string, PurchaseRequest[]>()
    for (const req of pending) {
      const supId = assignments[req.id]
      if (supId) {
        const list = groups.get(supId) ?? []
        list.push(req)
        groups.set(supId, list)
      }
    }
    return groups
  }, [pending, assignments])

  // Active supplier cards (suppliers that have items assigned)
  const activeSupplierCards = useMemo(() => {
    const cards: Array<{ supplier: Supplier; items: PurchaseRequest[] }> = []
    for (const [supId, items] of supplierGroups.entries()) {
      const sup = supplierMap.get(supId) ?? {
        id: supId,
        name: 'Supplier',
        contactInfo: null,
        address: null,
        version: 1,
        createdAt: '',
        updatedAt: '',
      }
      cards.push({ supplier: sup, items })
    }
    return cards.sort((a, b) => a.supplier.name.localeCompare(b.supplier.name))
  }, [supplierGroups, supplierMap])

  // Unassigned shortage items
  const unassignedItems = useMemo(
    () => pending.filter((req) => !assignments[req.id]),
    [pending, assignments],
  )

  const displayedShortages = shortageFilter === 'unassigned' ? unassignedItems : pending

  // Client-side date filter for pending shortages to ensure instantaneous response
  const filteredShortages = useMemo(() => {
    let result = displayedShortages
    if (shortageStartDate) {
      const from = new Date(shortageStartDate + 'T00:00:00')
      if (!Number.isNaN(from.getTime())) {
        result = result.filter((item) => new Date(item.createdAt) >= from)
      }
    }
    if (shortageEndDate) {
      const to = new Date(shortageEndDate + 'T23:59:59.999')
      if (!Number.isNaN(to.getTime())) {
        result = result.filter((item) => new Date(item.createdAt) <= to)
      }
    }
    return result
  }, [displayedShortages, shortageStartDate, shortageEndDate])

  const filteredOrders = poList

  const handleCreatePoForSupplier = async (supplierId: string, items: PurchaseRequest[]) => {
    if (submittingSupplierId || items.length === 0) return
    setSubmittingSupplierId(supplierId)

    const note = supplierNotes[supplierId]?.trim()
    const requestIds = items.map((i) => i.id).sort()
    const body = {
      supplierId,
      requestIds,
      ...(note ? { notes: note } : {}),
    }

    try {
      const po = await createPurchaseOrder(body, newIdempotencyKey())
      clearSupplier(supplierId)
      toast.success(`${po.poNumber} created for ${po.supplierName} with ${po.lines.length} lines.`)
      setReloadToken((n) => n + 1)
    } catch (err) {
      if (err instanceof ApiError && err.code === 'REQUESTS_UNAVAILABLE') {
        toast.error('Some requests were ordered or cancelled by another user. List refreshed.')
        setReloadToken((n) => n + 1)
      } else if (err instanceof ApiError && err.code === 'SUPPLIER_UNAVAILABLE') {
        toast.error('That supplier is no longer available. Please select another.')
        setSupplierToken((n) => n + 1)
      } else {
        toast.error(errorText(err, 'Could not create the purchase order.'))
      }
    } finally {
      setSubmittingSupplierId(null)
    }
  }

  const handlePrintSupplierCard = (supplier: Supplier, items: PurchaseRequest[]) => {
    const note = supplierNotes[supplier.id]
    printSupplierOrderSheet({ supplier, items, notes: note })
  }

  const exportPdf = async (id: string, detail?: PurchaseOrderDetail) => {
    if (busyId) return
    setBusyId(id)
    try {
      await downloadPurchaseOrderPdf(detail ?? (await getPurchaseOrder(id)))
    } catch (err) {
      toast.error(errorText(err, 'Could not generate the PDF.'))
    } finally {
      setBusyId(null)
    }
  }

  const cancelRequest = async (row: PurchaseRequest) => {
    if (busyId) return
    setBusyId(row.id)
    try {
      await cancelPurchaseRequest(row.id, row.version)
      unassignSupplier(row.id)
    } catch (err) {
      toast.error(errorText(err, 'Could not cancel the request.'))
    } finally {
      setBusyId(null)
      setReloadToken((n) => n + 1)
    }
  }

  const loadMoreRequests = async () => {
    if (!currentRequests?.cursor || loadingMore) return
    setLoadingMore('requests')
    try {
      const page = await listPurchaseRequests({
        status: 'Pending',
        limit: 100,
        from: shortageStartDate || undefined,
        to: shortageEndDate || undefined,
        cursor: currentRequests.cursor,
      })
      setRequests((prev) =>
        prev?.key === reloadToken
          ? { ...prev, items: [...prev.items, ...page.items], cursor: page.nextCursor }
          : prev,
      )
    } finally {
      setLoadingMore(null)
    }
  }

  const applyShortagePreset = (preset: 'today' | '7days' | '30days') => {
    if (shortagePreset === preset) {
      setShortageStartDate('')
      setShortageEndDate('')
      setShortagePreset(null)
      return
    }

    const today = toYmd(new Date())
    setShortagePreset(preset)
    if (preset === 'today') {
      setShortageStartDate(today)
      setShortageEndDate(today)
    } else if (preset === '7days') {
      setShortageStartDate(toYmd(new Date(Date.now() - 7 * 86400000)))
      setShortageEndDate(today)
    } else if (preset === '30days') {
      setShortageStartDate(toYmd(new Date(Date.now() - 30 * 86400000)))
      setShortageEndDate(today)
    }
  }

  const applyPoPreset = (preset: 'today' | '7days' | '30days' | 'all') => {
    if (preset === 'all') {
      setPoStartDate('')
      setPoEndDate('')
      setPoPreset(null)
      return
    }

    const today = toYmd(new Date())
    setPoPreset(preset)
    if (preset === 'today') {
      setPoStartDate(today)
      setPoEndDate(today)
    } else if (preset === '7days') {
      setPoStartDate(toYmd(new Date(Date.now() - 7 * 86400000)))
      setPoEndDate(today)
    } else if (preset === '30days') {
      setPoStartDate(toYmd(new Date(Date.now() - 30 * 86400000)))
      setPoEndDate(today)
    }
  }

  return (
    <>
      <PageHeader
        title="Procurement"
        actions={
          <button
            type="button"
            onClick={() => setSupplierFormOpen(true)}
            aria-label="Add Supplier"
            className="inline-flex items-center gap-1.5 rounded-xl border border-slate-300 bg-white px-2.5 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs"
          >
            <Plus className="size-3.5 shrink-0" aria-hidden />
            <span className="hidden sm:inline">Add Supplier</span>
          </button>
        }
      />

      {/* 1. SUPPLIER ORDERS SECTION (Hidden when empty) */}
      {activeSupplierCards.length > 0 && (
        <section className="mb-7">
          <div className="mb-3 flex items-center justify-between">
            <h2 className="text-base font-semibold tracking-tight text-slate-900">Supplier Orders</h2>
            <span className="inline-flex items-center rounded-full bg-emerald-50 border border-emerald-200 px-2.5 py-0.5 text-xs font-semibold text-emerald-800">
              {activeSupplierCards.length} {activeSupplierCards.length === 1 ? 'order' : 'orders'} ready
            </span>
          </div>

          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {activeSupplierCards.map(({ supplier, items }) => (
              <SupplierCard
                key={supplier.id}
                supplier={supplier}
                items={items}
                note={supplierNotes[supplier.id] ?? ''}
                onUnassignItem={(reqId) => unassignSupplier(reqId)}
                onUpdateNote={(note) => setSupplierNote(supplier.id, note)}
                onPrint={() => handlePrintSupplierCard(supplier, items)}
                onCreatePo={() => void handleCreatePoForSupplier(supplier.id, items)}
                isSubmitting={submittingSupplierId === supplier.id}
              />
            ))}
          </div>
        </section>
      )}

      {/* 2. COLLAPSIBLE PENDING SHORTAGES SECTION (Minimized / closed by default) */}
      <section className="mb-7 overflow-hidden rounded-2xl border border-slate-200/80 bg-white shadow-sm">
        <button
          type="button"
          onClick={() => setShortagesOpen((v) => !v)}
          aria-expanded={shortagesOpen}
          aria-controls="pending-shortages-panel"
          className="flex w-full items-center justify-between px-4 py-3.5 text-start hover:bg-slate-50/80 transition"
        >
          <div className="flex items-center gap-3">
            <div className="flex size-8 shrink-0 items-center justify-center rounded-xl bg-emerald-50 text-emerald-700">
              <Building2 className="size-4" aria-hidden />
            </div>
            <h2 className="text-sm font-semibold text-slate-900">Pending Shortages</h2>
          </div>
          <div className="flex items-center gap-2">
            {pending.length > 0 && (
              <span className="rounded-full bg-slate-100 px-2.5 py-0.5 text-xs font-medium text-slate-600">
                {unassignedItems.length} unassigned / {pending.length} total
              </span>
            )}
            <ChevronDown
              className={cn('size-4 text-slate-400 transition-transform duration-200', shortagesOpen && 'rotate-180')}
              aria-hidden
            />
          </div>
        </button>

        {shortagesOpen && (
          <div id="pending-shortages-panel" className="border-t border-slate-100">
            {/* Filter toolbar: View Toggle & Date Range Filter */}
            <div className="flex flex-wrap items-center justify-between gap-3 bg-slate-50/60 px-4 py-3 text-xs border-b border-slate-100">
              <div className="flex items-center gap-2">
                <span className="text-xs text-slate-500 font-medium">Filter view:</span>
                <div className="flex items-center gap-1 rounded-xl border border-slate-200 bg-white p-1 shadow-2xs">
                  <button
                    type="button"
                    onClick={() => setShortageFilter('unassigned')}
                    className={cn(
                      'rounded-lg px-2.5 py-1 text-xs font-medium transition',
                      shortageFilter === 'unassigned'
                        ? 'bg-emerald-600 text-white font-semibold shadow-2xs'
                        : 'text-slate-600 hover:text-slate-900',
                    )}
                  >
                    Unassigned ({unassignedItems.length})
                  </button>
                  <button
                    type="button"
                    onClick={() => setShortageFilter('all')}
                    className={cn(
                      'rounded-lg px-2.5 py-1 text-xs font-medium transition',
                      shortageFilter === 'all'
                        ? 'bg-emerald-600 text-white font-semibold shadow-2xs'
                        : 'text-slate-600 hover:text-slate-900',
                    )}
                  >
                    All Pending ({pending.length})
                  </button>
                </div>
              </div>

              {/* Date Filter & Presets */}
              <div className="flex flex-wrap items-center gap-2">
                <span className="inline-flex items-center gap-1 font-medium text-slate-600">
                  <Calendar className="size-3.5 text-slate-400" /> Date:
                </span>
                <div className="flex flex-wrap items-center gap-1.5">
                  <input
                    type="date"
                    value={shortageStartDate}
                    onChange={(e) => {
                      setShortageStartDate(e.target.value)
                      setShortagePreset(null)
                    }}
                    aria-label="Filter shortages from date"
                    className="h-8 w-32 sm:w-auto rounded-xl border border-slate-200 bg-white px-2.5 text-xs text-slate-700 outline-none focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
                  />
                  <span className="text-slate-400 font-normal">to</span>
                  <input
                    type="date"
                    value={shortageEndDate}
                    onChange={(e) => {
                      setShortageEndDate(e.target.value)
                      setShortagePreset(null)
                    }}
                    aria-label="Filter shortages to date"
                    className="h-8 w-32 sm:w-auto rounded-xl border border-slate-200 bg-white px-2.5 text-xs text-slate-700 outline-none focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
                  />
                </div>

                {(shortageStartDate || shortageEndDate) && (
                  <button
                    type="button"
                    onClick={() => {
                      setShortageStartDate('')
                      setShortageEndDate('')
                      setShortagePreset(null)
                    }}
                    className="inline-flex items-center gap-1 rounded-xl px-2 py-1 text-xs font-medium text-slate-500 hover:bg-slate-200/80 hover:text-slate-800 transition"
                  >
                    <X className="size-3" /> Clear
                  </button>
                )}

                <div className="flex items-center gap-1">
                  <button
                    type="button"
                    onClick={() => applyShortagePreset('today')}
                    className={cn(
                      'rounded-xl px-2.5 py-1 text-xs font-medium transition',
                      shortagePreset === 'today' ? 'bg-emerald-600 text-white font-semibold' : 'text-slate-600 hover:bg-slate-200/60',
                    )}
                  >
                    Today
                  </button>
                  <button
                    type="button"
                    onClick={() => applyShortagePreset('7days')}
                    className={cn(
                      'rounded-xl px-2.5 py-1 text-xs font-medium transition',
                      shortagePreset === '7days' ? 'bg-emerald-600 text-white font-semibold' : 'text-slate-600 hover:bg-slate-200/60',
                    )}
                  >
                    7 Days
                  </button>
                  <button
                    type="button"
                    onClick={() => applyShortagePreset('30days')}
                    className={cn(
                      'rounded-xl px-2.5 py-1 text-xs font-medium transition',
                      shortagePreset === '30days' ? 'bg-emerald-600 text-white font-semibold' : 'text-slate-600 hover:bg-slate-200/60',
                    )}
                  >
                    30 Days
                  </button>
                </div>
              </div>
            </div>

            {requestsStatus === 'error' ? (
              <div className="p-4">
                <ErrorPanel text={currentRequests?.error ?? ''} onRetry={() => setReloadToken((n) => n + 1)} />
              </div>
            ) : requestsStatus === 'success' && filteredShortages.length === 0 ? (
              <div className="px-6 py-10 text-center text-sm text-slate-500">
                {shortageFilter === 'unassigned' && unassignedItems.length === 0 && pending.length > 0
                  ? 'All allocated'
                  : (shortageStartDate || shortageEndDate)
                    ? 'No matching shortages'
                    : 'No shortages'}
              </div>
            ) : (
              <div>
                {/* Mobile View: Native cards */}
                <div className="space-y-3 p-3.5 sm:hidden">
                  {filteredShortages.map((row) => {
                    const assignedSupplierId = assignments[row.id]
                    const assignedSupplier = assignedSupplierId ? supplierMap.get(assignedSupplierId) : null

                    return (
                      <div
                        key={row.id}
                        className={cn(
                          'rounded-2xl border border-slate-100 bg-white p-4 shadow-sm space-y-3',
                          assignedSupplierId && 'ring-1 ring-emerald-500/20',
                        )}
                      >
                        <div className="flex items-start justify-between gap-2">
                          <div>
                            <p className="font-bold text-slate-900">
                              {row.productTradeName || row.productItemName}
                            </p>
                            <p className="text-xs text-slate-500">
                              {[row.productTradeName ? row.productItemName : null, row.productBarcode]
                                .filter(Boolean)
                                .join(' · ')}
                            </p>
                          </div>
                          <span className="text-[11px] text-slate-400 whitespace-nowrap">{formatWhen(row.createdAt)}</span>
                        </div>

                        {row.notes && (
                          <div className="rounded-lg bg-slate-50 px-2.5 py-1.5 text-xs text-slate-600 italic">
                            {row.notes}
                          </div>
                        )}

                        <div className="grid grid-cols-3 gap-2 pt-1 border-t border-slate-100 text-xs items-center">
                          <div>
                            <span className="text-slate-400 block text-[11px] font-medium">Needed Qty</span>
                            <span className="font-bold text-slate-900 text-sm tabular-nums">
                              {formatDecimal(row.quantity)}
                            </span>
                          </div>
                          <div>
                            <span className="text-slate-400 block text-[11px] font-medium">Current Stock</span>
                            <StockBadge stock={row.productStock} productId={row.productId} />
                          </div>
                          <div>
                            <span className="text-slate-400 block text-[11px] font-medium">Bonus</span>
                            {row.productBonus ? (
                              <span className="inline-flex items-center px-2 py-0.5 rounded-md text-xs font-semibold bg-amber-50 text-amber-700 border border-amber-200">
                                {row.productBonus}
                              </span>
                            ) : (
                              <span className="text-slate-400 text-xs">—</span>
                            )}
                          </div>
                        </div>

                        <div className="flex items-center justify-between text-xs pt-1 border-t border-slate-100">
                          <span className="text-slate-400 text-[11px] font-medium">Allocation</span>
                          {assignedSupplier ? (
                            <span className="inline-flex items-center gap-1.5 rounded-full border border-emerald-200 bg-emerald-50 px-2.5 py-0.5 text-xs font-medium text-emerald-800">
                              <Building2 className="size-3 text-emerald-600" />
                              {assignedSupplier.name}
                            </span>
                          ) : (
                            <span className="rounded-full bg-slate-100 px-2 py-0.5 text-[11px] font-medium text-slate-500">
                              Unallocated
                            </span>
                          )}
                        </div>

                        <div className="pt-1 flex flex-col gap-2">
                          <button
                            type="button"
                            onClick={() => setAssigningRequest(row)}
                            className="w-full inline-flex h-9 items-center justify-center gap-1.5 rounded-xl bg-emerald-600 px-3 text-xs font-semibold text-white hover:bg-emerald-700 transition shadow-xs"
                          >
                            <Building2 className="size-3.5" aria-hidden />
                            {assignedSupplier ? 'Change Supplier' : 'Assign Supplier'}
                          </button>

                          <button
                            type="button"
                            disabled={busyId !== null}
                            onClick={() => void cancelRequest(row)}
                            className="w-full inline-flex h-9 items-center justify-center gap-1 rounded-xl border border-slate-200 px-3 text-xs font-medium text-slate-600 hover:bg-slate-50 disabled:opacity-60 transition"
                          >
                            {busyId === row.id ? (
                              <Loader2 className="size-3.5 animate-spin" aria-hidden />
                            ) : (
                              <XCircle className="size-3.5 text-slate-400" aria-hidden />
                            )}
                            Reject
                          </button>
                        </div>
                      </div>
                    )
                  })}
                </div>

                {/* Desktop View: Crisp white card table */}
                <div className="hidden sm:block w-full overflow-x-auto">
                  <table className="min-w-full text-sm">
                    <thead className="bg-slate-50 text-xs font-semibold uppercase tracking-wide text-slate-500 border-b border-slate-200">
                      <tr>
                        <th className="px-3 sm:px-4 py-3 text-start font-semibold">Product</th>
                        <th className="px-3 sm:px-4 py-3 text-end font-semibold">Qty</th>
                        <th className="px-3 sm:px-4 py-3 text-start font-semibold">Stock</th>
                        <th className="px-3 sm:px-4 py-3 text-start font-semibold">Bonus</th>
                        <th className="hidden md:table-cell px-3 sm:px-4 py-3 text-start font-semibold">Requested By</th>
                        <th className="hidden lg:table-cell px-3 sm:px-4 py-3 text-start font-semibold">Date</th>
                        <th className="hidden sm:table-cell px-3 sm:px-4 py-3 text-start font-semibold">Allocation</th>
                        <th className="px-3 sm:px-4 py-3 text-end font-semibold">
                          <span className="sr-only">Actions</span>
                        </th>
                      </tr>
                    </thead>
                    <tbody className={cn(requestsStatus === 'loading' && 'opacity-60')}>
                      {filteredShortages.map((row) => {
                        const assignedSupplierId = assignments[row.id]
                        const assignedSupplier = assignedSupplierId ? supplierMap.get(assignedSupplierId) : null

                        return (
                          <tr
                            key={row.id}
                            className={cn(
                              'border-t border-slate-100 hover:bg-slate-50/50 transition',
                              assignedSupplierId && 'bg-emerald-50/20',
                            )}
                          >
                            <td className="px-3 sm:px-4 py-3">
                              <p className="font-bold text-slate-900">
                                {row.productTradeName || row.productItemName}
                              </p>
                              <p className="text-xs text-slate-500">
                                {[row.productTradeName ? row.productItemName : null, row.productBarcode]
                                  .filter(Boolean)
                                  .join(' · ')}
                              </p>
                              <div className="mt-1 flex flex-wrap items-center gap-1.5 text-[11px] sm:hidden">
                                <span className="text-slate-500">{formatWhen(row.createdAt)}</span>
                                {assignedSupplier ? (
                                  <span className="font-medium text-emerald-700">· {assignedSupplier.name}</span>
                                ) : (
                                  <span className="text-slate-400">· Unallocated</span>
                                )}
                              </div>
                              {row.notes && <p className="mt-0.5 text-xs text-slate-400 italic">{row.notes}</p>}
                            </td>
                            <td className="px-3 sm:px-4 py-3 text-end font-semibold tabular-nums text-slate-900">
                              {formatDecimal(row.quantity)}
                            </td>
                            <td className="px-3 sm:px-4 py-3">
                              <StockBadge stock={row.productStock} productId={row.productId} />
                            </td>
                            <td className="px-3 sm:px-4 py-3">
                              {row.productBonus ? (
                                <span className="inline-flex items-center px-2 py-0.5 rounded-md text-xs font-semibold bg-amber-50 text-amber-700 border border-amber-200">
                                  {row.productBonus}
                                </span>
                              ) : (
                                <span className="text-slate-400 text-xs">—</span>
                              )}
                            </td>
                            <td className="hidden md:table-cell px-3 sm:px-4 py-3">
                              <p className="text-xs font-medium text-slate-900">{row.requestedBy.email}</p>
                              <span className="inline-flex rounded-full bg-slate-100 px-2 py-0.5 text-[11px] font-medium text-slate-600">
                                {row.requestedBy.role}
                              </span>
                            </td>
                            <td className="hidden lg:table-cell whitespace-nowrap px-3 sm:px-4 py-3 text-xs text-slate-600">
                              {formatWhen(row.createdAt)}
                            </td>
                            <td className="hidden sm:table-cell px-3 sm:px-4 py-3">
                              {assignedSupplier ? (
                                <span className="inline-flex items-center gap-1.5 rounded-full border border-emerald-200 bg-emerald-50 px-2.5 py-0.5 text-xs font-medium text-emerald-800">
                                  <Building2 className="size-3 text-emerald-600" />
                                  {assignedSupplier.name}
                                </span>
                              ) : (
                                <span className="text-xs text-slate-400">Unallocated</span>
                              )}
                            </td>
                            <td className="px-3 sm:px-4 py-3 text-end whitespace-nowrap">
                              <div className="inline-flex items-center gap-1.5">
                                <button
                                  type="button"
                                  onClick={() => setAssigningRequest(row)}
                                  className="inline-flex h-8 items-center gap-1.5 rounded-lg bg-emerald-600 px-2.5 text-xs font-semibold text-white hover:bg-emerald-700 transition shadow-xs"
                                >
                                  <Building2 className="size-3.5" aria-hidden />
                                  {assignedSupplier ? 'Change Supplier' : 'Assign Supplier'}
                                </button>

                                <button
                                  type="button"
                                  disabled={busyId !== null}
                                  onClick={() => void cancelRequest(row)}
                                  className="inline-flex h-8 items-center gap-1 rounded-lg border border-slate-300 px-2 text-xs font-medium text-slate-600 hover:bg-slate-50 disabled:opacity-60 transition"
                                  title="Reject / cancel request"
                                >
                                  {busyId === row.id ? (
                                    <Loader2 className="size-3.5 animate-spin" aria-hidden />
                                  ) : (
                                    <XCircle className="size-3.5 text-slate-400" aria-hidden />
                                  )}
                                  Reject
                                </button>
                              </div>
                            </td>
                          </tr>
                        )
                      })}
                    </tbody>
                  </table>
                </div>

                {currentRequests?.cursor && (
                  <div className="border-t border-slate-200 p-3">
                    <LoadMore busy={loadingMore === 'requests'} onClick={() => void loadMoreRequests()} />
                  </div>
                )}
              </div>
            )}
          </div>
        )}
      </section>

      {/* 3. COLLAPSIBLE PURCHASE ORDERS HISTORY (Hidden by default) */}
      <section className="overflow-hidden rounded-2xl border border-slate-200/80 bg-white shadow-sm">
        <button
          type="button"
          onClick={() => setPoHistoryOpen((v) => !v)}
          aria-expanded={poHistoryOpen}
          aria-controls="po-history-panel"
          className="flex w-full items-center justify-between px-4 py-3.5 text-start hover:bg-slate-50/80 transition"
        >
          <div className="flex items-center gap-3">
            <div className="flex size-8 shrink-0 items-center justify-center rounded-xl bg-slate-100 text-slate-600">
              <History className="size-4" aria-hidden />
            </div>
            <h2 className="text-sm font-semibold text-slate-900">Purchase Orders History</h2>
          </div>
          <div className="flex items-center gap-2">
            {poList.length > 0 && (
              <span className="rounded-full bg-slate-100 px-2.5 py-0.5 text-xs font-medium text-slate-600">
                {poList.length} orders
              </span>
            )}
            <ChevronDown
              className={cn('size-4 text-slate-400 transition-transform duration-200', poHistoryOpen && 'rotate-180')}
              aria-hidden
            />
          </div>
        </button>

        {poHistoryOpen && (
          <div id="po-history-panel" className="border-t border-slate-100">
            {/* Ultra-Clean Filter Header Section */}
            <div className="border-b border-slate-100 bg-slate-50/70 p-3 sm:p-4 space-y-3">
              {/* Row 1: Segmented Control Tabs */}
              <div className="flex flex-wrap items-center justify-between gap-2.5">
                <div className="inline-flex rounded-xl bg-slate-200/70 p-1 border border-slate-200/80 shadow-2xs">
                  <button
                    type="button"
                    onClick={() => setPoTab('PENDING')}
                    className={cn(
                      'inline-flex items-center gap-2 rounded-lg px-3.5 py-1.5 text-xs font-semibold transition',
                      poTab === 'PENDING'
                        ? 'bg-white text-slate-900 shadow-xs'
                        : 'text-slate-600 hover:text-slate-900 hover:bg-slate-200/50',
                    )}
                  >
                    <span>Pending</span>
                    {poTab === 'PENDING' && orders?.total !== undefined && (
                      <span className="rounded-full px-2 py-0.5 text-[10px] font-bold tabular-nums bg-amber-100 text-amber-800">
                        {orders.total}
                      </span>
                    )}
                  </button>

                  <button
                    type="button"
                    onClick={() => setPoTab('COMPLETED')}
                    className={cn(
                      'inline-flex items-center gap-2 rounded-lg px-3.5 py-1.5 text-xs font-semibold transition',
                      poTab === 'COMPLETED'
                        ? 'bg-white text-slate-900 shadow-xs'
                        : 'text-slate-600 hover:text-slate-900 hover:bg-slate-200/50',
                    )}
                  >
                    <span>Completed</span>
                    {poTab === 'COMPLETED' && orders?.total !== undefined && (
                      <span className="rounded-full px-2 py-0.5 text-[10px] font-bold tabular-nums bg-emerald-100 text-emerald-800">
                        {orders.total}
                      </span>
                    )}
                  </button>
                </div>

                <div className="text-xs text-slate-500">
                  <span className="hidden sm:inline">Showing </span>
                  <strong className="text-slate-800 tabular-nums">{orders?.total ?? filteredOrders.length}</strong>{' '}
                  {(orders?.total ?? filteredOrders.length) === 1 ? 'order' : 'orders'}
                </div>
              </div>

              {/* Row 2: Date Inputs & Quick Chips */}
              <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2.5 pt-0.5">
                {/* Date Range Inputs */}
                <div className="flex flex-wrap items-center gap-2">
                  <div className="inline-flex items-center gap-1.5 text-xs text-slate-600">
                    <Calendar className="size-3.5 text-slate-400" aria-hidden />
                    <span className="font-medium text-slate-700">Date:</span>
                  </div>

                  <div className="flex items-center gap-1.5">
                    <input
                      type="date"
                      value={poStartDate}
                      onChange={(e) => {
                        setPoStartDate(e.target.value)
                        setPoPreset(null)
                      }}
                      aria-label="Filter from date"
                      className="h-8 rounded-xl border border-slate-200 bg-white px-2.5 text-xs text-slate-700 outline-none focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 shadow-2xs"
                    />
                    <span className="text-slate-400 text-xs">to</span>
                    <input
                      type="date"
                      value={poEndDate}
                      onChange={(e) => {
                        setPoEndDate(e.target.value)
                        setPoPreset(null)
                      }}
                      aria-label="Filter to date"
                      className="h-8 rounded-xl border border-slate-200 bg-white px-2.5 text-xs text-slate-700 outline-none focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 shadow-2xs"
                    />
                  </div>

                  {(poStartDate || poEndDate) && (
                    <button
                      type="button"
                      onClick={() => {
                        setPoStartDate('')
                        setPoEndDate('')
                        setPoPreset(null)
                      }}
                      className="inline-flex items-center gap-1 rounded-xl px-2 py-1 text-xs font-medium text-slate-500 hover:bg-slate-200/80 hover:text-slate-800 transition"
                    >
                      <X className="size-3" aria-hidden /> Clear
                    </button>
                  )}
                </div>

                {/* Compact Date Preset Dropdown */}
                <div className="relative inline-flex items-center self-start sm:self-auto">
                  <select
                    value={poPreset ?? ((poStartDate || poEndDate) ? 'custom' : 'all')}
                    onChange={(e) => {
                      const val = e.target.value as 'today' | '7days' | '30days' | 'all'
                      applyPoPreset(val)
                    }}
                    aria-label="Filter by date preset"
                    className="h-8 rounded-xl border border-slate-200 bg-white pl-3 pr-8 text-xs font-semibold text-slate-700 shadow-2xs outline-none focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 cursor-pointer appearance-none hover:bg-slate-50 transition"
                  >
                    <option value="today">Today</option>
                    <option value="7days">Last 7 Days</option>
                    <option value="30days">Last 30 Days</option>
                    <option value="all">All Dates</option>
                    {poPreset === null && (poStartDate || poEndDate) && (
                      <option value="custom" disabled>Custom Range</option>
                    )}
                  </select>
                  <ChevronDown className="pointer-events-none absolute right-2.5 size-3.5 text-slate-400" aria-hidden />
                </div>
              </div>
            </div>

            {/* Orders Content */}
            {currentOrders?.error ? (
              <ErrorPanel text={currentOrders.error} onRetry={() => setReloadToken((n) => n + 1)} />
            ) : filteredOrders.length === 0 ? (
              <div className="p-8 text-center text-xs text-slate-500">
                {poTab === 'PENDING'
                  ? 'No pending purchase orders found for this period.'
                  : 'No completed purchase orders found for this period.'}
              </div>
            ) : (
              <div>
                {/* Mobile View: Native cards */}
                <div className="space-y-3 p-3.5 sm:hidden">
                  {filteredOrders.map((po) => (
                    <div
                      key={po.id}
                      className="rounded-2xl border border-slate-100 bg-white p-4 shadow-sm space-y-3"
                    >
                      <div className="flex items-start justify-between gap-2">
                        <div>
                          <div className="flex flex-wrap items-center gap-1.5">
                            <span className="font-mono text-xs font-bold text-slate-900 bg-slate-100 px-2 py-0.5 rounded-md">
                              {po.poNumber}
                            </span>
                            <POStatusBadge status={po.status} />
                            {po.sourceReceiptNo && (
                              <span className="inline-flex items-center text-[10px] font-mono font-medium text-emerald-800 bg-emerald-50 border border-emerald-200/60 px-1.5 py-0.5 rounded">
                                #{po.sourceReceiptNo}
                              </span>
                            )}
                          </div>
                          <p className="mt-1.5 font-semibold text-slate-900">{po.supplierName}</p>
                          {po.supplierContact && <p className="text-xs text-slate-500">{po.supplierContact}</p>}
                        </div>
                        <span className="text-[11px] text-slate-400 whitespace-nowrap">{formatWhen(po.createdAt)}</span>
                      </div>

                      <div className="flex items-center justify-between text-xs pt-1 border-t border-slate-100">
                        <span className="text-slate-500">
                          Created by: <span className="font-medium text-slate-700">{po.createdBy.email.split('@')[0]}</span>
                        </span>
                        <span className="font-semibold text-slate-800">
                          {po.lineCount} {po.lineCount === 1 ? 'line' : 'lines'}
                        </span>
                      </div>

                      <div className="pt-1 flex items-center gap-2">
                        <button
                          type="button"
                          onClick={() => setViewingPoId(po.id)}
                          className="flex-1 inline-flex h-9 items-center justify-center gap-1.5 rounded-xl border border-slate-200 bg-white px-2.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs"
                        >
                          <Eye className="size-3.5 text-slate-500" aria-hidden />
                          View
                        </button>
                        <button
                          type="button"
                          onClick={() => setReceivingPoId(po.id)}
                          className="flex-1 inline-flex h-9 items-center justify-center gap-1.5 rounded-xl border border-sky-200 bg-sky-50 px-2.5 text-xs font-semibold text-sky-800 hover:bg-sky-100 transition shadow-2xs"
                        >
                          <PackageCheck className="size-3.5 text-sky-600" aria-hidden />
                          Receive
                        </button>
                        <button
                          type="button"
                          disabled={busyId !== null}
                          onClick={() => void exportPdf(po.id)}
                          className="inline-flex h-9 items-center justify-center gap-1.5 rounded-xl border border-emerald-200 bg-emerald-50 px-3 text-xs font-semibold text-emerald-800 hover:bg-emerald-100 disabled:opacity-60 transition shadow-2xs"
                        >
                          {busyId === po.id ? (
                            <Loader2 className="size-3.5 animate-spin" aria-hidden />
                          ) : (
                            <FileDown className="size-3.5" aria-hidden />
                          )}
                          PDF
                        </button>
                      </div>
                    </div>
                  ))}
                </div>

                {/* Desktop View: Crisp white card table */}
                <div className="hidden sm:block w-full overflow-x-auto">
                  <table className="min-w-full text-sm">
                    <thead className="bg-slate-50 text-xs font-semibold uppercase tracking-wide text-slate-500 border-b border-slate-200">
                      <tr>
                        <th className="px-3 sm:px-4 py-3 text-start font-semibold">PO Number</th>
                        <th className="px-3 sm:px-4 py-3 text-start font-semibold">Status</th>
                        <th className="px-3 sm:px-4 py-3 text-start font-semibold">Supplier</th>
                        <th className="px-3 sm:px-4 py-3 text-end font-semibold">Lines</th>
                        <th className="hidden md:table-cell px-3 sm:px-4 py-3 text-start font-semibold">Created By</th>
                        <th className="hidden sm:table-cell px-3 sm:px-4 py-3 text-start font-semibold">Date</th>
                        <th className="px-3 sm:px-4 py-3 text-end font-semibold">
                          <span className="sr-only">Actions</span>
                        </th>
                      </tr>
                    </thead>
                    <tbody className={cn(!currentOrders && 'opacity-60')}>
                      {filteredOrders.map((po) => (
                        <tr key={po.id} className="border-t border-slate-100 hover:bg-slate-50/50 transition">
                          <td className="whitespace-nowrap px-3 sm:px-4 py-3 font-semibold tabular-nums text-slate-900">
                            <div>{po.poNumber}</div>
                            {po.sourceReceiptNo && (
                              <div
                                className="text-[11px] font-normal text-slate-400 font-mono truncate max-w-[120px]"
                                title={`Driver Receipt: ${po.sourceReceiptNo}`}
                              >
                                #{po.sourceReceiptNo}
                              </div>
                            )}
                          </td>
                          <td className="whitespace-nowrap px-3 sm:px-4 py-3">
                            <POStatusBadge status={po.status} />
                          </td>
                          <td className="px-3 sm:px-4 py-3">
                            <p className="font-medium text-slate-900">{po.supplierName}</p>
                            {po.supplierContact && <p className="text-xs text-slate-500">{po.supplierContact}</p>}
                            <p className="mt-0.5 text-[11px] text-slate-400 sm:hidden">{formatWhen(po.createdAt)}</p>
                          </td>
                          <td className="px-3 sm:px-4 py-3 text-end tabular-nums font-medium text-slate-700">{po.lineCount}</td>
                          <td className="hidden md:table-cell px-3 sm:px-4 py-3 text-xs text-slate-600">{po.createdBy.email}</td>
                          <td className="hidden sm:table-cell whitespace-nowrap px-3 sm:px-4 py-3 text-xs text-slate-600">
                            {formatWhen(po.createdAt)}
                          </td>
                          <td className="px-3 sm:px-4 py-3 text-end whitespace-nowrap">
                            <div className="inline-flex items-center gap-1.5">
                              <button
                                type="button"
                                onClick={() => setViewingPoId(po.id)}
                                title="View details"
                                aria-label="View details"
                                className="inline-flex h-8 items-center gap-1 rounded-lg border border-slate-200 bg-white px-2.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs"
                              >
                                <Eye className="size-3.5 text-slate-500" aria-hidden />
                                View
                              </button>
                              <button
                                type="button"
                                onClick={() => setReceivingPoId(po.id)}
                                title="Receive items"
                                aria-label="Receive items"
                                className="inline-flex h-8 items-center gap-1 rounded-lg border border-sky-200 bg-sky-50 px-2.5 text-xs font-semibold text-sky-800 hover:bg-sky-100 transition shadow-2xs"
                              >
                                <PackageCheck className="size-3.5 text-sky-600" aria-hidden />
                                Receive
                              </button>
                              <button
                                type="button"
                                disabled={busyId !== null}
                                onClick={() => void exportPdf(po.id)}
                                className="inline-flex h-8 items-center gap-1.5 rounded-lg border border-emerald-200 bg-emerald-50 px-2.5 text-xs font-semibold text-emerald-800 hover:bg-emerald-100 disabled:opacity-60 transition shadow-2xs"
                              >
                                {busyId === po.id ? (
                                  <Loader2 className="size-3.5 animate-spin" aria-hidden />
                                ) : (
                                  <FileDown className="size-3.5" aria-hidden />
                                )}
                                PDF
                              </button>
                            </div>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            )}

            <div className="border-t border-slate-200 px-4 py-3 bg-slate-50/40">
              <Pagination
                currentPage={poPage}
                totalPages={orders?.totalPages ?? 1}
                onPageChange={setPoPage}
                disabled={ordersStatus === 'loading'}
                className="pt-0"
              />
            </div>
          </div>
        )}
      </section>

      {/* Supplier Allocation Modal */}
      <AssignSupplierModal
        open={assigningRequest !== null}
        onClose={() => setAssigningRequest(null)}
        request={assigningRequest}
        currentSupplierId={assigningRequest ? assignments[assigningRequest.id] : undefined}
        suppliers={supplierList}
        onAssign={(reqId, supId) => assignSupplier(reqId, supId)}
        onOpenAddSupplier={() => {
          setAssigningRequest(null)
          setSupplierFormOpen(true)
        }}
      />

      {/* Add Supplier Modal */}
      <Modal open={supplierFormOpen} title="Add Supplier" onClose={() => setSupplierFormOpen(false)}>
        <SupplierForm
          onCancel={() => setSupplierFormOpen(false)}
          onSaved={(supplier) => {
            setSupplierFormOpen(false)
            setSuppliers((prev) => ({
              key: prev?.key ?? supplierToken,
              items: [...(prev?.items ?? []), supplier].sort((a, b) => a.name.localeCompare(b.name)),
            }))
            if (assigningRequest) {
              assignSupplier(assigningRequest.id, supplier.id)
              setAssigningRequest(null)
            }
          }}
        />
      </Modal>

      {/* Purchase Order Full Details Modal */}
      <PurchaseOrderDetailsModal
        open={viewingPoId !== null}
        poId={viewingPoId}
        onClose={() => setViewingPoId(null)}
        onPOUpdated={(updated) => {
          setOrders((prev) =>
            prev
              ? {
                  ...prev,
                  items: prev.items.map((po) =>
                    po.id === updated.id
                      ? {
                          ...po,
                          status: updated.status,
                          receiptImageUrl: updated.receiptImageUrl,
                          sourceReceiptNo: updated.sourceReceiptNo,
                        }
                      : po,
                  ),
                }
              : prev,
          )
        }}
      />

      {/* Goods Receipt / Receiving Modal */}
      <ReceivePOModal
        open={receivingPoId !== null}
        poId={receivingPoId}
        onClose={() => setReceivingPoId(null)}
        onPOUpdated={(updated) => {
          setOrders((prev) =>
            prev
              ? {
                  ...prev,
                  items: prev.items.map((po) =>
                    po.id === updated.id ? { ...po, status: updated.status, sourceReceiptNo: updated.sourceReceiptNo } : po,
                  ),
                }
              : prev,
          )
        }}
      />
    </>
  )
}

function ErrorPanel({ text, onRetry }: { text: string; onRetry: () => void }) {
  return (
    <div role="alert" className="flex flex-col items-center gap-3 rounded-2xl border border-slate-200 bg-white px-6 py-10 text-sm text-slate-600">
      <p>{text}</p>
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

function LoadMore({ busy, onClick }: { busy: boolean; onClick: () => void }) {
  return (
    <div className="flex justify-center sm:justify-start">
      <button
        type="button"
        disabled={busy}
        onClick={onClick}
        className="w-full sm:w-auto inline-flex h-9 items-center justify-center gap-2 rounded-xl border border-slate-300 bg-white px-4 text-xs font-semibold text-slate-700 hover:bg-slate-50 disabled:opacity-60 transition shadow-2xs"
      >
        {busy && <Loader2 className="size-4 animate-spin" aria-hidden />}
        Load more
      </button>
    </div>
  )
}
