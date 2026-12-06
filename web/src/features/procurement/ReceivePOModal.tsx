import {
  Building2,
  Check,
  CheckCircle2,
  Clock,
  Loader2,
  PackageCheck,
  RotateCw,
} from 'lucide-react'
import { useEffect, useState } from 'react'
import { Modal } from '../../components/Modal'
import { toast } from '../../components/toast.store'
import { ApiError, NetworkError } from '../../lib/api'
import { cn } from '../../lib/cn'
import { formatDecimal } from '../../lib/decimal'
import { useStockStore } from '../products/stock.store'
import {
  getPurchaseOrder,
  receivePurchaseOrderLine,
  updatePurchaseOrderSourceReceipt,
  type POStatus,
  type PurchaseOrderDetail,
} from './procurement.api'

interface ReceivePOModalProps {
  open: boolean
  poId: string | null
  onClose: () => void
  onPOUpdated?: (order: PurchaseOrderDetail) => void
}

function StatusBadge({ status }: { status: POStatus }) {
  if (status === 'COMPLETED') {
    return (
      <span className="inline-flex items-center gap-1 rounded-full bg-emerald-100 px-2.5 py-0.5 text-[11px] font-semibold text-emerald-800">
        <PackageCheck className="size-3" aria-hidden />
        Completed
      </span>
    )
  }
  if (status === 'PARTIAL') {
    return (
      <span className="inline-flex items-center gap-1 rounded-full bg-sky-100 px-2.5 py-0.5 text-[11px] font-semibold text-sky-800">
        <Clock className="size-3" aria-hidden />
        Partial
      </span>
    )
  }
  return (
    <span className="inline-flex items-center gap-1 rounded-full bg-amber-100 px-2.5 py-0.5 text-[11px] font-semibold text-amber-800">
      <Clock className="size-3" aria-hidden />
      Pending
    </span>
  )
}

export function ReceivePOModal({ open, poId, onClose, onPOUpdated }: ReceivePOModalProps) {
  const [order, setOrder] = useState<PurchaseOrderDetail | null>(null)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [reloadToken, setReloadToken] = useState(0)
  const [busyLineIds, setBusyLineIds] = useState<Set<string>>(new Set())
  const [sourceReceiptNo, setSourceReceiptNo] = useState('')
  const [savingSourceReceipt, setSavingSourceReceipt] = useState(false)

  useEffect(() => {
    if (!open || !poId) {
      setOrder(null)
      setError(null)
      setLoading(false)
      setBusyLineIds(new Set())
      setSourceReceiptNo('')
      return
    }

    let isMounted = true
    setLoading(true)
    setError(null)

    getPurchaseOrder(poId)
      .then((data) => {
        if (isMounted) {
          setOrder(data)
          setSourceReceiptNo(data.sourceReceiptNo ?? '')
          setLoading(false)
        }
      })
      .catch((err: unknown) => {
        if (!isMounted) return
        setLoading(false)
        if (err instanceof NetworkError) {
          setError('Offline: cannot load purchase order details without a connection.')
        } else if (err instanceof ApiError) {
          setError(err.message)
        } else {
          setError('Failed to load purchase order details.')
        }
      })

    return () => {
      isMounted = false
    }
  }, [open, poId, reloadToken])

  const handleSaveSourceReceipt = async () => {
    if (!order || !poId) return
    const trimmed = sourceReceiptNo.trim()
    const currentVal = order.sourceReceiptNo ?? ''
    if (trimmed === currentVal) return
    setSavingSourceReceipt(true)
    try {
      const serverOrder = await updatePurchaseOrderSourceReceipt(poId, trimmed || null)
      setOrder(serverOrder)
      onPOUpdated?.(serverOrder)
    } catch {
      toast.error('Failed to save source receipt number')
    } finally {
      setSavingSourceReceipt(false)
    }
  }

  const handleDone = async () => {
    await handleSaveSourceReceipt()
    onClose()
  }

  const handleToggleLine = async (lineId: string, currentStatus: boolean, productId: string, itemName: string, qty: string) => {
    if (!order || !poId || busyLineIds.has(lineId)) return

    const newStatus = !currentStatus
    const previousOrder = order

    // 1. Optimistic update
    const updatedLines = order.lines.map((l) => (l.id === lineId ? { ...l, isReceived: newStatus } : l))
    const totalCount = updatedLines.length
    const receivedCount = updatedLines.filter((l) => l.isReceived).length
    const newPoStatus: POStatus =
      totalCount > 0 && receivedCount === totalCount ? 'COMPLETED' : receivedCount > 0 ? 'PARTIAL' : 'PENDING'

    const optimisticOrder: PurchaseOrderDetail = {
      ...order,
      status: newPoStatus,
      lines: updatedLines,
    }

    setOrder(optimisticOrder)
    setBusyLineIds((prev) => new Set(prev).add(lineId))

    try {
      const serverOrder = await receivePurchaseOrderLine(poId, {
        lineId,
        isReceived: newStatus,
        sourceReceiptNo: sourceReceiptNo.trim() || null,
      })
      setOrder(serverOrder)
      onPOUpdated?.(serverOrder)

      // Refresh stock in reactive store across tabs
      void useStockStore.getState().refreshStock(productId)

      if (newStatus) {
        toast.success(`Received ${itemName} (+${formatDecimal(qty)})`)
      } else {
        toast.info(`Unmarked ${itemName}`)
      }
    } catch (err: unknown) {
      // Revert optimistic update
      setOrder(previousOrder)
      const msg = err instanceof ApiError ? err.message : 'Failed to update receiving status'
      toast.error(msg)
    } finally {
      setBusyLineIds((prev) => {
        const next = new Set(prev)
        next.delete(lineId)
        return next
      })
    }
  }

  const totalLines = order?.lines.length ?? 0
  const receivedLines = order?.lines.filter((l) => l.isReceived).length ?? 0
  const percentReceived = totalLines > 0 ? Math.round((receivedLines / totalLines) * 100) : 0

  const title = order ? `Receive PO: ${order.poNumber}` : 'Receive Purchase Order'

  return (
    <Modal open={open} title={title} onClose={onClose} size="lg">
      <div className="flex min-h-0 flex-1 flex-col">
        {loading ? (
          <div className="flex flex-col items-center justify-center p-12 text-slate-500">
            <Loader2 className="size-8 animate-spin text-emerald-600" aria-hidden />
            <p className="mt-2 text-xs font-medium">Loading items for receiving...</p>
          </div>
        ) : error ? (
          <div className="p-6 text-center">
            <p className="text-sm text-red-600">{error}</p>
            <button
              type="button"
              onClick={() => setReloadToken((n) => n + 1)}
              className="mt-3 inline-flex items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50"
            >
              <RotateCw className="size-3.5" aria-hidden />
              Retry
            </button>
          </div>
        ) : order ? (
          <>
            <div className="flex-1 space-y-4 overflow-y-auto px-4 py-4 sm:px-6">
              {/* Top Summary Card */}
              <div className="rounded-2xl border border-slate-200/80 bg-slate-50/70 p-4 shadow-2xs space-y-3.5">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div className="flex items-center gap-2">
                    <span className="font-mono text-base font-bold text-slate-900">{order.poNumber}</span>
                    <StatusBadge status={order.status} />
                  </div>

                  <div className="flex items-center gap-1.5 text-xs text-slate-600">
                    <Building2 className="size-3.5 text-emerald-600" aria-hidden />
                    <span className="font-semibold">{order.supplierName}</span>
                  </div>
                </div>

                {/* Source Receipt Number Field */}
                <div className="pt-3 border-t border-slate-200/70">
                  <label htmlFor="source-receipt-no" className="block text-xs font-semibold text-slate-700 mb-1">
                    Source Receipt Number <span className="font-normal text-slate-400">(Optional)</span>
                  </label>
                  <div className="relative flex items-center">
                    <input
                      id="source-receipt-no"
                      type="text"
                      value={sourceReceiptNo}
                      onChange={(e) => setSourceReceiptNo(e.target.value)}
                      onBlur={() => void handleSaveSourceReceipt()}
                      placeholder="e.g. REC-1082, Paper invoice # from driver..."
                      maxLength={100}
                      className="block h-10 w-full rounded-xl border border-slate-200/80 bg-white px-3.5 pe-9 text-xs text-slate-900 placeholder:text-slate-400 outline-none transition focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 shadow-2xs"
                    />
                    {savingSourceReceipt && (
                      <div className="absolute end-3">
                        <Loader2 className="size-3.5 animate-spin text-emerald-600" aria-hidden />
                      </div>
                    )}
                  </div>
                  <p className="mt-1 text-[11px] text-slate-400">
                    Physical receipt or invoice number provided by the supplier's driver.
                  </p>
                </div>

                {/* Progress Bar & Status Text */}
                <div className="pt-3 border-t border-slate-200/70">
                  <div className="flex items-center justify-between text-xs">
                    <span className="font-medium text-slate-700">
                      Received <strong className="tabular-nums font-bold text-slate-900">{receivedLines}</strong> of{' '}
                      <strong className="tabular-nums font-bold text-slate-900">{totalLines}</strong> items
                    </span>
                    <span className="font-bold tabular-nums text-emerald-700">{percentReceived}%</span>
                  </div>
                  <div className="mt-2 h-2.5 w-full overflow-hidden rounded-full bg-slate-200/80">
                    <div
                      className="h-full bg-emerald-600 transition-all duration-300 ease-out"
                      style={{ width: `${percentReceived}%` }}
                    />
                  </div>
                </div>
              </div>

              {/* Receiving Checklist */}
              <div>
                <div className="mb-2 flex items-center justify-between px-1">
                  <h3 className="text-xs font-semibold uppercase tracking-wider text-slate-500">
                    Items to Receive ({totalLines})
                  </h3>
                  <span className="text-[11px] text-slate-400">Tap item to check in or undo</span>
                </div>

                <div className="space-y-2.5">
                  {order.lines.map((line) => {
                    const isBusy = busyLineIds.has(line.id)
                    const isReceived = line.isReceived

                    return (
                      <div
                        key={line.id}
                        onClick={() =>
                          void handleToggleLine(
                            line.id,
                            isReceived,
                            line.productId,
                            line.tradeName || line.itemName,
                            line.quantity,
                          )
                        }
                        role="button"
                        tabIndex={0}
                        onKeyDown={(e) => {
                          if (e.key === ' ' || e.key === 'Enter') {
                            e.preventDefault()
                            void handleToggleLine(
                              line.id,
                              isReceived,
                              line.productId,
                              line.tradeName || line.itemName,
                              line.quantity,
                            )
                          }
                        }}
                        className={cn(
                          'group flex items-start gap-3 rounded-2xl border p-3.5 text-start transition cursor-pointer select-none shadow-2xs',
                          isReceived
                            ? 'border-emerald-200 bg-emerald-50/40 hover:bg-emerald-50/60'
                            : 'border-slate-200/90 bg-white hover:border-slate-300 hover:bg-slate-50/50',
                          isBusy && 'opacity-60 pointer-events-none',
                        )}
                      >
                        {/* Checkbox Icon */}
                        <div className="mt-0.5 shrink-0">
                          {isBusy ? (
                            <div className="flex size-6 items-center justify-center rounded-lg border border-slate-300 bg-white">
                              <Loader2 className="size-3.5 animate-spin text-emerald-600" aria-hidden />
                            </div>
                          ) : isReceived ? (
                            <div className="flex size-6 items-center justify-center rounded-lg bg-emerald-600 text-white shadow-2xs transition">
                              <Check className="size-4 stroke-[2.5]" aria-hidden />
                            </div>
                          ) : (
                            <div className="flex size-6 items-center justify-center rounded-lg border-2 border-slate-300 bg-white group-hover:border-emerald-500 transition" />
                          )}
                        </div>

                        {/* Item Details */}
                        <div className="min-w-0 flex-1">
                          <div className="flex flex-wrap items-baseline gap-1.5">
                            <span
                              className={cn(
                                'font-bold text-sm leading-snug',
                                isReceived ? 'text-emerald-950' : 'text-slate-900',
                              )}
                            >
                              {line.tradeName || line.itemName}
                            </span>
                            {line.bonus && (
                              <span className="inline-flex items-center rounded-md bg-emerald-100/70 px-2 py-0.5 text-[11px] font-medium text-emerald-800">
                                Bonus: {line.bonus}
                              </span>
                            )}
                          </div>

                          <p className="mt-0.5 truncate text-xs text-slate-500">
                            {[line.tradeName ? line.itemName : null, line.barcode].filter(Boolean).join(' · ') ||
                              'No details'}
                          </p>
                        </div>

                        {/* Quantity and Status */}
                        <div className="text-end shrink-0 pl-2">
                          <div
                            className={cn(
                              'text-sm font-bold tabular-nums',
                              isReceived ? 'text-emerald-700' : 'text-slate-900',
                            )}
                          >
                            +{formatDecimal(line.quantity)}
                          </div>
                          <span
                            className={cn(
                              'inline-block mt-0.5 text-[11px] font-medium',
                              isReceived ? 'text-emerald-600' : 'text-slate-400',
                            )}
                          >
                            {isReceived ? 'Received' : 'Pending'}
                          </span>
                        </div>
                      </div>
                    )
                  })}
                </div>
              </div>
            </div>

            {/* Footer */}
            <div className="flex items-center justify-between border-t border-slate-200 px-4 py-3 pb-[max(0.75rem,env(safe-area-inset-bottom))] sm:px-6">
              <div className="text-xs text-slate-500">
                {percentReceived === 100 ? (
                  <span className="inline-flex items-center gap-1 font-semibold text-emerald-700">
                    <CheckCircle2 className="size-3.5" aria-hidden />
                    All items received into inventory
                  </span>
                ) : (
                  <span>
                    {totalLines - receivedLines} {totalLines - receivedLines === 1 ? 'item' : 'items'} remaining
                  </span>
                )}
              </div>
              <button
                type="button"
                onClick={() => void handleDone()}
                className="h-9 rounded-lg border border-slate-300 bg-white px-4 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition"
              >
                Done
              </button>
            </div>
          </>
        ) : null}
      </div>
    </Modal>
  )
}
