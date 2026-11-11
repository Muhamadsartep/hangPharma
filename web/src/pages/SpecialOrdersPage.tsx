import {
  ArrowLeft,
  ArrowRight,
  Check,
  CheckCircle2,
  ChevronDown,
  Clock,
  FileText,
  Loader2,
  Pencil,
  Plus,
  RotateCw,
  Search,
  Trash2,
  X,
} from 'lucide-react'
import { useEffect, useMemo, useState } from 'react'
import { PageHeader } from '../components/PageHeader'
import { toast } from '../components/toast.store'
import { usePermissions } from '../features/auth/usePermissions'
import {
  createSpecialOrder,
  deleteSpecialOrder,
  listSpecialOrders,
  updateSpecialOrder,
  updateSpecialOrderStatus,
  type SpecialOrder,
  type SpecialOrderStatus,
} from '../features/special-orders/special-orders.api'
import { ApiError, NetworkError } from '../lib/api'
import { cn } from '../lib/cn'

interface ColumnConfig {
  status: SpecialOrderStatus
  label: string
  subtext: string
  badgeClass: string
  borderClass: string
  headerBg: string
  nextStatus?: SpecialOrderStatus
  nextLabel?: string
  prevStatus?: SpecialOrderStatus
  prevLabel?: string
}

const COLUMNS: ColumnConfig[] = [
  {
    status: 'PENDING',
    label: 'Pending',
    subtext: 'Needs leads or research',
    badgeClass: 'bg-amber-100 text-amber-800',
    borderClass: 'border-amber-200/80',
    headerBg: 'bg-amber-50/80',
    nextStatus: 'SOURCING',
    nextLabel: 'Start Sourcing',
  },
  {
    status: 'SOURCING',
    label: 'Sourcing',
    subtext: 'Contacting suppliers',
    badgeClass: 'bg-sky-100 text-sky-800',
    borderClass: 'border-sky-200/80',
    headerBg: 'bg-sky-50/80',
    nextStatus: 'ORDERED',
    nextLabel: 'Mark Ordered',
    prevStatus: 'PENDING',
    prevLabel: 'Back to Pending',
  },
  {
    status: 'ORDERED',
    label: 'Ordered',
    subtext: 'Awaiting delivery',
    badgeClass: 'bg-indigo-100 text-indigo-800',
    borderClass: 'border-indigo-200/80',
    headerBg: 'bg-indigo-50/80',
    nextStatus: 'RESOLVED',
    nextLabel: 'Mark Resolved',
    prevStatus: 'SOURCING',
    prevLabel: 'Back to Sourcing',
  },
  {
    status: 'RESOLVED',
    label: 'Resolved',
    subtext: 'Acquired / Fulfilled',
    badgeClass: 'bg-emerald-100 text-emerald-800',
    borderClass: 'border-emerald-200/80',
    headerBg: 'bg-emerald-50/80',
    prevStatus: 'SOURCING',
    prevLabel: 'Reopen',
  },
]

const formatWhen = (iso: string): string => {
  const date = new Date(iso)
  if (Number.isNaN(date.getTime())) return iso
  return new Intl.DateTimeFormat(undefined, { dateStyle: 'medium', timeStyle: 'short' }).format(date)
}

export default function SpecialOrdersPage() {
  const { hasPermission } = usePermissions()
  const canDelete = hasPermission('DELETE_RECORDS')
  const [items, setItems] = useState<SpecialOrder[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [reloadToken, setReloadToken] = useState(0)

  // Search filter
  const [searchQuery, setSearchQuery] = useState('')

  // Quick Add State
  const [newItemName, setNewItemName] = useState('')
  const [newNotes, setNewNotes] = useState('')
  const [showNotesField, setShowNotesField] = useState(false)
  const [submittingAdd, setSubmittingAdd] = useState(false)

  // Item Action Loading State
  const [busyItemId, setBusyItemId] = useState<string | null>(null)

  // Edit Notes Modal State
  const [editingItem, setEditingItem] = useState<SpecialOrder | null>(null)
  const [editNotesValue, setEditNotesValue] = useState('')
  const [savingNotes, setSavingNotes] = useState(false)

  // Mobile Accordion open state (default: Pending & Sourcing open)
  const [mobileExpanded, setMobileExpanded] = useState<Record<SpecialOrderStatus, boolean>>({
    PENDING: true,
    SOURCING: true,
    ORDERED: false,
    RESOLVED: false,
  })

  // Load items
  useEffect(() => {
    let isMounted = true
    setLoading(true)
    setError(null)

    listSpecialOrders()
      .then((data) => {
        if (isMounted) {
          setItems(data)
          setLoading(false)
        }
      })
      .catch((err: unknown) => {
        if (!isMounted) return
        setLoading(false)
        if (err instanceof NetworkError) {
          setError('Offline: unable to fetch rare items tracker.')
        } else if (err instanceof ApiError) {
          setError(err.message)
        } else {
          setError('Could not load rare items tracker.')
        }
      })

    return () => {
      isMounted = false
    }
  }, [reloadToken])

  // Filter items by search query
  const filteredItems = useMemo(() => {
    const q = searchQuery.trim().toLowerCase()
    if (!q) return items
    return items.filter(
      (item) =>
        item.itemName.toLowerCase().includes(q) ||
        (item.notes && item.notes.toLowerCase().includes(q)),
    )
  }, [items, searchQuery])

  // Group items by status
  const groupedByStatus = useMemo(() => {
    const map: Record<SpecialOrderStatus, SpecialOrder[]> = {
      PENDING: [],
      SOURCING: [],
      ORDERED: [],
      RESOLVED: [],
    }
    for (const item of filteredItems) {
      if (map[item.status]) {
        map[item.status].push(item)
      }
    }
    return map
  }, [filteredItems])

  // Quick Add Item
  const handleQuickAdd = async (e: React.FormEvent) => {
    e.preventDefault()
    const trimmed = newItemName.trim()
    if (!trimmed || submittingAdd) return

    setSubmittingAdd(true)
    try {
      const created = await createSpecialOrder({
        itemName: trimmed,
        notes: newNotes.trim() || undefined,
      })
      setItems((prev) => [created, ...prev])
      setNewItemName('')
      setNewNotes('')
      setShowNotesField(false)
      toast.success(`"${created.itemName}" added to Pending.`)
    } catch (err) {
      const msg = err instanceof ApiError ? err.message : 'Could not add item.'
      toast.error(msg)
    } finally {
      setSubmittingAdd(false)
    }
  }

  // Update Status
  const handleStatusChange = async (item: SpecialOrder, nextStatus: SpecialOrderStatus) => {
    if (busyItemId) return
    setBusyItemId(item.id)
    try {
      const updated = await updateSpecialOrderStatus(item.id, nextStatus)
      setItems((prev) => prev.map((it) => (it.id === item.id ? updated : it)))
      toast.success(`Moved "${item.itemName}" to ${nextStatus.toLowerCase()}.`)
    } catch (err) {
      const msg = err instanceof ApiError ? err.message : 'Failed to update status.'
      toast.error(msg)
    } finally {
      setBusyItemId(null)
    }
  }

  // Delete Item
  const handleDelete = async (item: SpecialOrder) => {
    if (busyItemId) return
    if (!window.confirm(`Remove "${item.itemName}" from tracking?`)) return

    setBusyItemId(item.id)
    try {
      await deleteSpecialOrder(item.id)
      setItems((prev) => prev.filter((it) => it.id !== item.id))
      toast.success(`Removed "${item.itemName}".`)
    } catch (err) {
      const msg = err instanceof ApiError ? err.message : 'Failed to delete item.'
      toast.error(msg)
    } finally {
      setBusyItemId(null)
    }
  }

  // Save Sourcing Notes
  const handleSaveNotes = async () => {
    if (!editingItem || savingNotes) return
    setSavingNotes(true)
    try {
      const updated = await updateSpecialOrder(editingItem.id, {
        notes: editNotesValue.trim(),
      })
      setItems((prev) => prev.map((it) => (it.id === editingItem.id ? updated : it)))
      setEditingItem(null)
      toast.success('Notes updated.')
    } catch (err) {
      const msg = err instanceof ApiError ? err.message : 'Failed to save notes.'
      toast.error(msg)
    } finally {
      setSavingNotes(false)
    }
  }

  const toggleMobileExpanded = (status: SpecialOrderStatus) => {
    setMobileExpanded((prev) => ({ ...prev, [status]: !prev[status] }))
  }

  return (
    <>
      <PageHeader
        title="Rare Items"
        actions={
          <button
            type="button"
            onClick={() => setReloadToken((n) => n + 1)}
            disabled={loading}
            aria-label="Reload tracker"
            className="inline-flex size-9 items-center justify-center rounded-lg border border-slate-200 bg-white text-slate-600 hover:bg-slate-50 transition shadow-2xs"
          >
            <RotateCw className={cn('size-4', loading && 'animate-spin')} aria-hidden />
          </button>
        }
      />

      {/* Quick Add Bar & Search Bar */}
      <div className="mb-5 rounded-2xl border border-slate-200/80 bg-white p-3.5 sm:p-4 shadow-sm space-y-3">
        <form onSubmit={handleQuickAdd} className="space-y-2.5">
          <div className="flex flex-col sm:flex-row gap-2">
            <div className="relative flex-1">
              <input
                type="text"
                value={newItemName}
                onChange={(e) => setNewItemName(e.target.value)}
                placeholder="Enter hard-to-find item or medicine name..."
                required
                disabled={submittingAdd}
                className="w-full h-10 rounded-xl border border-slate-200/90 bg-slate-50/70 px-3.5 text-sm outline-none transition placeholder:text-slate-400 focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
              />
            </div>
            <div className="flex items-center gap-2 shrink-0">
              <button
                type="button"
                onClick={() => setShowNotesField(!showNotesField)}
                className={cn(
                  'h-10 px-3 rounded-xl border text-xs font-semibold transition inline-flex items-center gap-1.5',
                  showNotesField
                    ? 'border-emerald-300 bg-emerald-50 text-emerald-800'
                    : 'border-slate-200 bg-slate-50/70 text-slate-600 hover:bg-slate-100',
                )}
              >
                <FileText className="size-3.5" aria-hidden />
                {showNotesField ? 'Hide hints' : 'Add hints'}
              </button>
              <button
                type="submit"
                disabled={submittingAdd || !newItemName.trim()}
                className="flex-1 sm:flex-none h-10 inline-flex items-center justify-center gap-1.5 rounded-xl bg-emerald-600 px-4 text-xs font-semibold text-white hover:bg-emerald-700 disabled:opacity-50 transition shadow-xs"
              >
                {submittingAdd ? (
                  <Loader2 className="size-4 animate-spin" aria-hidden />
                ) : (
                  <Plus className="size-4" aria-hidden />
                )}
                Track Item
              </button>
            </div>
          </div>

          {showNotesField && (
            <div className="pt-1">
              <textarea
                value={newNotes}
                onChange={(e) => setNewNotes(e.target.value)}
                placeholder="Sourcing hints, supplier leads, pharmacy contacts, or urgency notes..."
                rows={2}
                disabled={submittingAdd}
                className="w-full rounded-xl border border-slate-200/90 bg-slate-50/70 p-3 text-xs outline-none transition placeholder:text-slate-400 focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
              />
            </div>
          )}
        </form>

        {/* Global Keyword Filter */}
        <div className="relative pt-1 border-t border-slate-100">
          <Search className="pointer-events-none absolute start-3 top-3.5 size-3.5 text-slate-400" aria-hidden />
          <input
            type="search"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Filter tracker by medicine or notes..."
            className="w-full h-8 rounded-lg bg-slate-50/80 ps-8 pe-3 text-xs outline-none transition placeholder:text-slate-400 focus:bg-white focus:ring-1 focus:ring-emerald-500"
          />
        </div>
      </div>

      {/* Main Content Area */}
      {loading ? (
        <div className="flex flex-col items-center justify-center py-16 text-slate-500">
          <Loader2 className="size-8 animate-spin text-emerald-600" aria-hidden />
          <p className="mt-2 text-xs font-medium">Loading sourcing tracker...</p>
        </div>
      ) : error ? (
        <div role="alert" className="flex flex-col items-center gap-3 rounded-2xl border border-slate-200 bg-white p-10 text-center text-sm text-slate-600">
          <p>{error}</p>
          <button
            type="button"
            onClick={() => setReloadToken((n) => n + 1)}
            className="inline-flex items-center gap-1.5 rounded-lg border border-slate-300 px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50"
          >
            <RotateCw className="size-3.5" aria-hidden /> Retry
          </button>
        </div>
      ) : (
        <>
          {/* ======================================================== */}
          {/* DESKTOP KANBAN BOARD (Columns for Pending, Sourcing, Ordered, Resolved) */}
          {/* ======================================================== */}
          <div className="hidden lg:grid grid-cols-4 gap-4 items-start pb-8">
            {COLUMNS.map((col) => {
              const colItems = groupedByStatus[col.status]
              return (
                <div
                  key={col.status}
                  className={cn(
                    'rounded-2xl border bg-slate-50/70 p-3 flex flex-col min-h-[500px]',
                    col.borderClass,
                  )}
                >
                  {/* Column Header */}
                  <div className={cn('rounded-xl p-2.5 mb-3 flex items-center justify-between', col.headerBg)}>
                    <div>
                      <div className="flex items-center gap-2">
                        <span className="font-bold text-sm text-slate-900">{col.label}</span>
                        <span className={cn('text-xs font-bold px-2 py-0.5 rounded-full', col.badgeClass)}>
                          {colItems.length}
                        </span>
                      </div>
                      <p className="text-[11px] text-slate-500 mt-0.5">{col.subtext}</p>
                    </div>
                  </div>

                  {/* Column Card Stack */}
                  <div className="flex-1 space-y-2.5 overflow-y-auto">
                    {colItems.length === 0 ? (
                      <div className="rounded-xl border border-dashed border-slate-200 bg-white/50 p-6 text-center text-xs text-slate-400">
                        No {col.label.toLowerCase()} items
                      </div>
                    ) : (
                      colItems.map((item) => (
                        <ItemCard
                          key={item.id}
                          item={item}
                          col={col}
                          busy={busyItemId === item.id}
                          canDelete={canDelete}
                          onStatusChange={handleStatusChange}
                          onDelete={handleDelete}
                          onEditNotes={(it) => {
                            setEditingItem(it)
                            setEditNotesValue(it.notes ?? '')
                          }}
                        />
                      ))
                    )}
                  </div>
                </div>
              )
            })}
          </div>

          {/* ======================================================== */}
          {/* MOBILE EXPANDABLE SECTIONS (Stacked Accordions) */}
          {/* ======================================================== */}
          <div className="lg:hidden space-y-3 pb-8">
            {COLUMNS.map((col) => {
              const colItems = groupedByStatus[col.status]
              const isExpanded = mobileExpanded[col.status]

              return (
                <div
                  key={col.status}
                  className={cn(
                    'overflow-hidden rounded-2xl border bg-white shadow-2xs transition-all',
                    col.borderClass,
                  )}
                >
                  {/* Section Accordion Header */}
                  <button
                    type="button"
                    onClick={() => toggleMobileExpanded(col.status)}
                    className={cn(
                      'w-full flex items-center justify-between p-3.5 text-start transition',
                      col.headerBg,
                    )}
                  >
                    <div className="flex items-center gap-2.5">
                      <span className="font-bold text-sm text-slate-900">{col.label}</span>
                      <span className={cn('text-xs font-bold px-2.5 py-0.5 rounded-full', col.badgeClass)}>
                        {colItems.length}
                      </span>
                    </div>
                    <ChevronDown
                      className={cn(
                        'size-4 text-slate-400 transition-transform duration-200',
                        isExpanded && 'rotate-180',
                      )}
                      aria-hidden
                    />
                  </button>

                  {/* Section Content */}
                  {isExpanded && (
                    <div className="p-3 bg-slate-50/50 space-y-2.5 border-t border-slate-100">
                      {colItems.length === 0 ? (
                        <div className="rounded-xl border border-dashed border-slate-200 bg-white p-5 text-center text-xs text-slate-400">
                          No {col.label.toLowerCase()} items
                        </div>
                      ) : (
                        colItems.map((item) => (
                          <ItemCard
                            key={item.id}
                            item={item}
                            col={col}
                            busy={busyItemId === item.id}
                            canDelete={canDelete}
                            onStatusChange={handleStatusChange}
                            onDelete={handleDelete}
                            onEditNotes={(it) => {
                              setEditingItem(it)
                              setEditNotesValue(it.notes ?? '')
                            }}
                          />
                        ))
                      )}
                    </div>
                  )}
                </div>
              )
            })}
          </div>
        </>
      )}

      {/* Edit Notes Modal */}
      {editingItem && (
        <div
          role="dialog"
          aria-modal="true"
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs"
        >
          <div className="w-full max-w-md rounded-2xl bg-white p-5 shadow-2xl space-y-4">
            <div className="flex items-center justify-between border-b border-slate-100 pb-3">
              <div>
                <h3 className="text-sm font-semibold text-slate-900">Sourcing Notes</h3>
                <p className="text-xs text-slate-500 mt-0.5 truncate max-w-xs">{editingItem.itemName}</p>
              </div>
              <button
                type="button"
                onClick={() => setEditingItem(null)}
                aria-label="Close"
                className="inline-flex size-8 items-center justify-center rounded-lg text-slate-400 hover:bg-slate-100"
              >
                <X className="size-4" aria-hidden />
              </button>
            </div>

            <div>
              <label htmlFor="edit-notes-input" className="sr-only">
                Sourcing Notes
              </label>
              <textarea
                id="edit-notes-input"
                value={editNotesValue}
                onChange={(e) => setEditNotesValue(e.target.value)}
                placeholder="Where to look, supplier leads, pharmacy phone numbers, or urgency..."
                rows={4}
                className="w-full rounded-xl border border-slate-200 bg-slate-50/70 p-3 text-xs outline-none transition placeholder:text-slate-400 focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
              />
            </div>

            <div className="flex justify-end gap-2 pt-2">
              <button
                type="button"
                onClick={() => setEditingItem(null)}
                className="h-9 px-3.5 rounded-lg border border-slate-200 bg-white text-xs font-semibold text-slate-700 hover:bg-slate-50"
              >
                Cancel
              </button>
              <button
                type="button"
                disabled={savingNotes}
                onClick={() => void handleSaveNotes()}
                className="h-9 px-4 inline-flex items-center gap-1.5 rounded-lg bg-emerald-600 text-xs font-semibold text-white hover:bg-emerald-700 disabled:opacity-60"
              >
                {savingNotes ? <Loader2 className="size-3.5 animate-spin" /> : <Check className="size-3.5" />}
                Save Notes
              </button>
            </div>
          </div>
        </div>
      )}
    </>
  )
}

function ItemCard({
  item,
  col,
  busy,
  canDelete = false,
  onStatusChange,
  onDelete,
  onEditNotes,
}: {
  item: SpecialOrder
  col: ColumnConfig
  busy: boolean
  canDelete?: boolean
  onStatusChange: (item: SpecialOrder, status: SpecialOrderStatus) => void
  onDelete: (item: SpecialOrder) => void
  onEditNotes: (item: SpecialOrder) => void
}) {
  return (
    <div className="rounded-xl border border-slate-200/80 bg-white p-3.5 shadow-2xs space-y-2.5 transition hover:shadow-xs">
      {/* Top Title & Delete */}
      <div className="flex items-start justify-between gap-2">
        <h4 className="font-semibold text-sm text-slate-900 leading-snug break-words flex-1">
          {item.itemName}
        </h4>
        {canDelete && (
          <button
            type="button"
            onClick={() => onDelete(item)}
            disabled={busy}
            title="Remove item"
            aria-label={`Remove ${item.itemName}`}
            className="inline-flex size-6 shrink-0 items-center justify-center rounded text-slate-300 hover:text-red-600 hover:bg-red-50 transition"
          >
            <Trash2 className="size-3.5" aria-hidden />
          </button>
        )}
      </div>

      {/* Sourcing Notes Box */}
      <div
        onClick={() => onEditNotes(item)}
        role="button"
        tabIndex={0}
        onKeyDown={(e) => {
          if (e.key === 'Enter' || e.key === ' ') {
            e.preventDefault()
            onEditNotes(item)
          }
        }}
        title="Click to edit notes"
        className="group relative cursor-pointer rounded-lg border border-slate-100 bg-slate-50/70 p-2.5 text-xs text-slate-600 hover:bg-slate-100/70 transition"
      >
        {item.notes ? (
          <p className="whitespace-pre-line leading-relaxed text-slate-700">{item.notes}</p>
        ) : (
          <span className="italic text-slate-400 flex items-center gap-1">
            <Plus className="size-3" aria-hidden /> Add sourcing hints / leads...
          </span>
        )}
        <span className="absolute end-2 top-2 opacity-0 group-hover:opacity-100 transition text-slate-400">
          <Pencil className="size-3" aria-hidden />
        </span>
      </div>

      {/* Card Metadata */}
      <div className="flex items-center justify-between text-[11px] text-slate-400 pt-1 border-t border-slate-100">
        <div className="flex items-center gap-1">
          <Clock className="size-3" aria-hidden />
          <span>{formatWhen(item.updatedAt)}</span>
        </div>
        {item.createdBy && (
          <span className="truncate max-w-[120px]" title={item.createdBy.email}>
            {item.createdBy.email.split('@')[0]}
          </span>
        )}
      </div>

      {/* Action Buttons: Next / Previous Status Transitions */}
      <div className="pt-1 flex items-center gap-1.5">
        {col.prevStatus && (
          <button
            type="button"
            disabled={busy}
            onClick={() => onStatusChange(item, col.prevStatus!)}
            title={col.prevLabel}
            aria-label={col.prevLabel}
            className="inline-flex size-7 items-center justify-center rounded-lg border border-slate-200 bg-slate-50 text-slate-500 hover:bg-slate-100 hover:text-slate-700 transition disabled:opacity-50"
          >
            <ArrowLeft className="size-3" aria-hidden />
          </button>
        )}

        {col.nextStatus ? (
          <button
            type="button"
            disabled={busy}
            onClick={() => onStatusChange(item, col.nextStatus!)}
            className="flex-1 inline-flex h-8 items-center justify-center gap-1.5 rounded-lg bg-emerald-600 px-2.5 text-xs font-semibold text-white hover:bg-emerald-700 active:scale-95 disabled:opacity-50 transition shadow-2xs"
          >
            {busy ? (
              <Loader2 className="size-3 animate-spin" aria-hidden />
            ) : col.nextStatus === 'RESOLVED' ? (
              <CheckCircle2 className="size-3.5" aria-hidden />
            ) : (
              <ArrowRight className="size-3.5" aria-hidden />
            )}
            <span>{col.nextLabel}</span>
          </button>
        ) : (
          <button
            type="button"
            disabled={busy}
            onClick={() => onStatusChange(item, 'SOURCING')}
            className="flex-1 inline-flex h-8 items-center justify-center gap-1.5 rounded-lg border border-slate-200 bg-white px-2.5 text-xs font-semibold text-slate-600 hover:bg-slate-50 transition shadow-2xs"
          >
            <RotateCw className="size-3" aria-hidden />
            <span>Reopen</span>
          </button>
        )}
      </div>
    </div>
  )
}
