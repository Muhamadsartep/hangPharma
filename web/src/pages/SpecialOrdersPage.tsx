import {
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
import { ConfirmModal } from '../components/ConfirmModal'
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

interface StatusMeta {
  label: string
  badge: string
  dot: string
}

const STATUS_CONFIG: Record<SpecialOrderStatus, StatusMeta> = {
  PENDING: {
    label: 'Pending',
    badge: 'bg-amber-50 text-amber-800 border-amber-200/80',
    dot: 'bg-amber-500',
  },
  SOURCING: {
    label: 'Sourcing',
    badge: 'bg-sky-50 text-sky-800 border-sky-200/80',
    dot: 'bg-sky-500',
  },
  ORDERED: {
    label: 'Ordered',
    badge: 'bg-indigo-50 text-indigo-800 border-indigo-200/80',
    dot: 'bg-indigo-500',
  },
  RESOLVED: {
    label: 'Resolved',
    badge: 'bg-emerald-50 text-emerald-800 border-emerald-200/80',
    dot: 'bg-emerald-500',
  },
}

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

  // Delete Confirm Modal State
  const [itemToDelete, setItemToDelete] = useState<SpecialOrder | null>(null)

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
      toast.success(`Updated "${item.itemName}" to ${STATUS_CONFIG[nextStatus].label}.`)
    } catch (err) {
      const msg = err instanceof ApiError ? err.message : 'Failed to update status.'
      toast.error(msg)
    } finally {
      setBusyItemId(null)
    }
  }

  // Toggle Resolved shortcut
  const handleToggleResolved = async (item: SpecialOrder) => {
    const nextStatus: SpecialOrderStatus = item.status === 'RESOLVED' ? 'PENDING' : 'RESOLVED'
    await handleStatusChange(item, nextStatus)
  }

  // Delete Item
  const handleDelete = async (item: SpecialOrder) => {
    if (busyItemId) return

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
      setItemToDelete(null)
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

      {/* Quick Add Bar & Search Bar (Kept intact) */}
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
                className="w-full h-10 rounded-xl border border-slate-200/90 bg-slate-50/70 px-3.5 text-[16px] sm:text-sm outline-none transition placeholder:text-slate-400 focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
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
                className="w-full rounded-xl border border-slate-200/90 bg-slate-50/70 p-3 text-[16px] sm:text-xs outline-none transition placeholder:text-slate-400 focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
              />
            </div>
          )}
        </form>

        {/* Keyword Filter */}
        <div className="relative pt-1 border-t border-slate-100">
          <Search className="pointer-events-none absolute start-3 top-3.5 size-3.5 text-slate-400" aria-hidden />
          <input
            type="search"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Filter tracker by medicine or notes..."
            className="w-full h-9 rounded-lg bg-slate-50/80 ps-8 pe-8 text-[16px] sm:text-xs outline-none transition placeholder:text-slate-400 focus:bg-white focus:ring-1 focus:ring-emerald-500"
          />
          {searchQuery && (
            <button
              type="button"
              onClick={() => setSearchQuery('')}
              className="absolute end-2.5 top-3 p-1 text-slate-400 hover:text-slate-600 rounded"
              aria-label="Clear filter"
            >
              <X className="size-3.5" aria-hidden />
            </button>
          )}
        </div>
      </div>

      {/* Main Content: Single Simple Vertical List */}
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
      ) : filteredItems.length === 0 ? (
        <div className="rounded-2xl border border-dashed border-slate-200 bg-white p-12 text-center space-y-2">
          <p className="text-sm font-semibold text-slate-700">
            {searchQuery ? `No items match "${searchQuery}"` : 'No rare items tracked yet'}
          </p>
          <p className="text-xs text-slate-400">
            {searchQuery
              ? 'Try another search term or clear the filter.'
              : 'Add hard-to-find medicines or rare items in the form above to track sourcing.'}
          </p>
          {searchQuery && (
            <button
              type="button"
              onClick={() => setSearchQuery('')}
              className="mt-2 inline-flex items-center gap-1 text-xs font-semibold text-emerald-600 hover:underline"
            >
              Clear filter
            </button>
          )}
        </div>
      ) : (
        <div className="space-y-2.5 pb-8">
          <div className="flex items-center justify-between px-1 text-xs text-slate-500 font-medium">
            <span>
              {filteredItems.length} {filteredItems.length === 1 ? 'item' : 'items'} tracked
            </span>
          </div>

          <ul className="space-y-2">
            {filteredItems.map((item) => {
              const statusCfg = STATUS_CONFIG[item.status]
              const isResolved = item.status === 'RESOLVED'
              const isBusy = busyItemId === item.id

              return (
                <li
                  key={item.id}
                  className={cn(
                    'group rounded-2xl border bg-white p-3.5 sm:p-4 shadow-sm transition hover:shadow-xs',
                    isResolved ? 'border-slate-200/60 bg-slate-50/40' : 'border-slate-200/90',
                  )}
                >
                  <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                    {/* Item Details */}
                    <div className="min-w-0 flex-1 space-y-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <span
                          className={cn(
                            'text-sm sm:text-base font-bold text-slate-900 leading-snug break-words',
                            isResolved && 'line-through text-slate-500',
                          )}
                        >
                          {item.itemName}
                        </span>

                        {/* Interactive Status Badge Pill */}
                        <div className="relative inline-flex items-center" title="Click to change status">
                          <span
                            className={cn(
                              'inline-flex items-center gap-1.5 rounded-full border px-2.5 py-0.5 text-xs font-bold transition shadow-2xs',
                              statusCfg.badge,
                            )}
                          >
                            <span className={cn('size-1.5 rounded-full', statusCfg.dot)} />
                            {statusCfg.label}
                            <ChevronDown className="size-3 opacity-60" aria-hidden />
                          </span>
                          <select
                            value={item.status}
                            disabled={isBusy}
                            onChange={(e) =>
                              void handleStatusChange(item, e.target.value as SpecialOrderStatus)
                            }
                            aria-label={`Change status for ${item.itemName}`}
                            className="absolute inset-0 w-full h-full opacity-0 cursor-pointer"
                          >
                            <option value="PENDING">Pending</option>
                            <option value="SOURCING">Sourcing</option>
                            <option value="ORDERED">Ordered</option>
                            <option value="RESOLVED">Resolved</option>
                          </select>
                        </div>
                      </div>

                      {/* Sourcing hints / notes */}
                      {item.notes ? (
                        <p
                          onClick={() => {
                            setEditingItem(item)
                            setEditNotesValue(item.notes ?? '')
                          }}
                          title="Click to edit notes"
                          className="text-xs text-slate-600 leading-relaxed whitespace-pre-line cursor-pointer hover:text-slate-900 transition"
                        >
                          {item.notes}
                        </p>
                      ) : (
                        <button
                          type="button"
                          onClick={() => {
                            setEditingItem(item)
                            setEditNotesValue('')
                          }}
                          className="inline-flex items-center gap-1 text-xs text-slate-400 hover:text-slate-600 italic transition"
                        >
                          <Plus className="size-3" /> Add hints or supplier contacts...
                        </button>
                      )}

                      {/* Timestamps & Creator */}
                      <div className="flex flex-wrap items-center gap-2 pt-1 text-[11px] text-slate-400">
                        <span className="inline-flex items-center gap-1">
                          <Clock className="size-3" />
                          {formatWhen(item.updatedAt)}
                        </span>
                        {item.createdBy && (
                          <>
                            <span>·</span>
                            <span>{item.createdBy.email.split('@')[0]}</span>
                          </>
                        )}
                      </div>
                    </div>

                    {/* Action Buttons */}
                    <div className="flex items-center gap-1.5 shrink-0 self-end sm:self-center border-t sm:border-0 pt-2 sm:pt-0 border-slate-100">
                      {/* Quick Mark Resolved / Reopen Button */}
                      <button
                        type="button"
                        disabled={isBusy}
                        onClick={() => void handleToggleResolved(item)}
                        title={isResolved ? 'Reopen as Pending' : 'Mark as Resolved'}
                        aria-label={isResolved ? 'Reopen as Pending' : 'Mark as Resolved'}
                        className={cn(
                          'inline-flex items-center gap-1 h-8 px-2.5 rounded-xl text-xs font-semibold transition shadow-2xs',
                          isResolved
                            ? 'bg-emerald-50 text-emerald-700 hover:bg-emerald-100 border border-emerald-200/80'
                            : 'border border-slate-200 bg-slate-50 text-slate-600 hover:bg-emerald-50 hover:text-emerald-700 hover:border-emerald-200',
                        )}
                      >
                        {isBusy ? (
                          <Loader2 className="size-3.5 animate-spin" />
                        ) : isResolved ? (
                          <>
                            <CheckCircle2 className="size-3.5 text-emerald-600" />
                            <span>Resolved</span>
                          </>
                        ) : (
                          <>
                            <Check className="size-3.5 text-slate-500" />
                            <span>Resolve</span>
                          </>
                        )}
                      </button>

                      {/* Edit Notes */}
                      <button
                        type="button"
                        onClick={() => {
                          setEditingItem(item)
                          setEditNotesValue(item.notes ?? '')
                        }}
                        title="Edit hints"
                        aria-label="Edit hints"
                        className="inline-flex size-8 items-center justify-center rounded-xl border border-slate-200 text-slate-400 hover:bg-slate-100 hover:text-slate-600 transition"
                      >
                        <Pencil className="size-3.5" />
                      </button>

                      {/* Delete item */}
                      {canDelete && (
                        <button
                          type="button"
                          disabled={isBusy}
                          onClick={() => setItemToDelete(item)}
                          title="Delete item"
                          aria-label={`Delete ${item.itemName}`}
                          className="inline-flex size-8 items-center justify-center rounded-xl border border-slate-200 text-slate-400 hover:bg-red-50 hover:text-red-600 hover:border-red-200 transition"
                        >
                          <Trash2 className="size-3.5" />
                        </button>
                      )}
                    </div>
                  </div>
                </li>
              )
            })}
          </ul>
        </div>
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
                <h3 className="text-sm font-semibold text-slate-900">Sourcing Hints & Notes</h3>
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
                className="w-full rounded-xl border border-slate-200 bg-slate-50/70 p-3 text-[16px] sm:text-xs outline-none transition placeholder:text-slate-400 focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20"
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

      {/* Delete Item Confirmation Modal */}
      <ConfirmModal
        open={Boolean(itemToDelete)}
        title="Remove Tracked Item?"
        description={
          itemToDelete ? (
            <>
              Are you sure you want to remove <span className="font-semibold text-slate-900">{itemToDelete.itemName}</span> from rare item tracking? This action cannot be undone.
            </>
          ) : undefined
        }
        confirmText="Remove Item"
        variant="danger"
        busy={Boolean(itemToDelete && busyItemId === itemToDelete.id)}
        onClose={() => setItemToDelete(null)}
        onConfirm={async () => {
          if (itemToDelete) {
            await handleDelete(itemToDelete)
          }
        }}
      />
    </>
  )
}
