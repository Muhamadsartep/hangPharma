import {
  Building2,
  Calendar,
  Camera,
  Check,
  Clock,
  ExternalLink,
  FileDown,
  FileText,
  Image as ImageIcon,
  Loader2,
  Maximize2,
  PackageCheck,
  RotateCw,
  User,
} from 'lucide-react'
import { useEffect, useRef, useState } from 'react'
import { Modal } from '../../components/Modal'
import { toast } from '../../components/toast.store'
import { ApiError, NetworkError } from '../../lib/api'
import { cn } from '../../lib/cn'
import { formatDecimal } from '../../lib/decimal'
import {
  getPurchaseOrder,
  uploadPurchaseOrderReceipt,
  type POStatus,
  type PurchaseOrderDetail,
} from './procurement.api'
import { downloadPurchaseOrderPdf } from './purchase-order-pdf'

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

interface PurchaseOrderDetailsModalProps {
  open: boolean
  poId: string | null
  onClose: () => void
  onPOUpdated?: (order: PurchaseOrderDetail) => void
}

const formatDateTime = (iso: string): string => {
  const date = new Date(iso)
  if (Number.isNaN(date.getTime())) return iso
  return new Intl.DateTimeFormat(undefined, { dateStyle: 'medium', timeStyle: 'short' }).format(date)
}

export function PurchaseOrderDetailsModal({ open, poId, onClose, onPOUpdated }: PurchaseOrderDetailsModalProps) {
  const [order, setOrder] = useState<PurchaseOrderDetail | null>(null)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [reloadToken, setReloadToken] = useState(0)
  const [exporting, setExporting] = useState(false)
  const [uploadingReceipt, setUploadingReceipt] = useState(false)
  const [previewModalOpen, setPreviewModalOpen] = useState(false)
  const fileInputRef = useRef<HTMLInputElement>(null)

  useEffect(() => {
    if (!open || !poId) {
      setOrder(null)
      setError(null)
      setLoading(false)
      return
    }

    let isMounted = true
    setLoading(true)
    setError(null)

    getPurchaseOrder(poId)
      .then((data) => {
        if (isMounted) {
          setOrder(data)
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

  const handleReceiptFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0]
    if (!file || !order) return

    setUploadingReceipt(true)
    try {
      const updated = await uploadPurchaseOrderReceipt(order.id, file)
      setOrder(updated)
      onPOUpdated?.(updated)
      toast.success('Receipt image uploaded.')
    } catch (err: unknown) {
      const msg = err instanceof ApiError ? err.message : 'Failed to upload receipt image.'
      toast.error(msg)
    } finally {
      setUploadingReceipt(false)
      if (fileInputRef.current) fileInputRef.current.value = ''
    }
  }

  const handleExportPdf = async () => {
    if (!order) return
    setExporting(true)
    try {
      await downloadPurchaseOrderPdf(order)
    } finally {
      setExporting(false)
    }
  }

  const title = order ? `Purchase Order ${order.poNumber}` : 'Purchase Order Details'

  return (
    <>
      <Modal open={open} title={title} onClose={onClose} size="lg">
        <div className="flex min-h-0 flex-1 flex-col">
        {loading ? (
          <div className="flex flex-col items-center justify-center p-12 text-slate-500">
            <Loader2 className="size-8 animate-spin text-emerald-600" aria-hidden />
            <p className="mt-2 text-xs font-medium">Loading order details...</p>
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
              <div className="rounded-2xl border border-slate-200/80 bg-slate-50/70 p-4 shadow-2xs">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div>
                    <div className="flex items-center gap-2">
                      <span className="font-mono text-base font-bold text-slate-900">{order.poNumber}</span>
                      <StatusBadge status={order.status} />
                    </div>
                    <div className="mt-1.5 flex flex-wrap items-center gap-2 text-xs text-slate-500">
                      <div className="flex items-center gap-1.5">
                        <Calendar className="size-3.5 text-slate-400" aria-hidden />
                        <span>{formatDateTime(order.createdAt)}</span>
                      </div>
                      {order.sourceReceiptNo && (
                        <span className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-2 py-0.5 text-xs text-slate-700 shadow-2xs">
                          <FileText className="size-3 text-emerald-600" aria-hidden />
                          <span className="text-slate-400">Driver Receipt:</span>
                          <span className="font-mono font-bold text-slate-900">{order.sourceReceiptNo}</span>
                        </span>
                      )}
                    </div>
                  </div>

                  <div className="text-end">
                    <span className="text-[10px] font-semibold uppercase tracking-wider text-slate-400">Total lines</span>
                    <p className="text-base font-bold tabular-nums text-slate-900">{order.lineCount}</p>
                  </div>
                </div>

                {/* Supplier & Creator Details */}
                <div className="mt-3.5 grid gap-3 border-t border-slate-200/70 pt-3 sm:grid-cols-2">
                  <div className="flex items-start gap-2">
                    <Building2 className="size-4 shrink-0 text-emerald-600 mt-0.5" aria-hidden />
                    <div className="min-w-0 text-xs">
                      <p className="font-semibold text-slate-900">{order.supplierName}</p>
                      {order.supplierContact && <p className="text-slate-500">{order.supplierContact}</p>}
                      {order.supplierAddress && <p className="truncate text-slate-400">{order.supplierAddress}</p>}
                    </div>
                  </div>

                  <div className="flex items-start gap-2 sm:justify-end">
                    <User className="size-4 shrink-0 text-slate-400 mt-0.5" aria-hidden />
                    <div className="text-xs sm:text-end">
                      <span className="text-slate-400">Created by</span>
                      <p className="font-medium text-slate-700">{order.createdBy.email}</p>
                    </div>
                  </div>
                </div>

                {order.notes && (
                  <div className="mt-3 rounded-xl border border-amber-200/60 bg-amber-50/60 p-2.5 text-xs text-amber-900">
                    <span className="font-semibold">Notes:</span> {order.notes}
                  </div>
                )}
              </div>

              {/* Receipt Image Section */}
              <div className="rounded-2xl border border-slate-200/80 bg-white p-3.5 shadow-2xs">
                <div className="flex items-center justify-between mb-2.5">
                  <div className="flex items-center gap-1.5 text-xs font-semibold uppercase tracking-wider text-slate-500">
                    <ImageIcon className="size-3.5 text-slate-400" aria-hidden />
                    <span>Physical Receipt / Invoice</span>
                  </div>
                  {order.receiptImageUrl && (
                    <span className="inline-flex items-center gap-1 rounded-md bg-emerald-50 px-2 py-0.5 text-[11px] font-medium text-emerald-700">
                      Attached
                    </span>
                  )}
                </div>

                <input
                  ref={fileInputRef}
                  type="file"
                  accept="image/*"
                  onChange={(e) => void handleReceiptFileChange(e)}
                  className="hidden"
                />

                {order.receiptImageUrl ? (
                  <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-slate-100 bg-slate-50/60 p-2.5">
                    <div className="flex items-center gap-3">
                      {/* Clickable Thumbnail */}
                      <div
                        role="button"
                        tabIndex={0}
                        onClick={() => setPreviewModalOpen(true)}
                        onKeyDown={(e) => {
                          if (e.key === ' ' || e.key === 'Enter') {
                            e.preventDefault()
                            setPreviewModalOpen(true)
                          }
                        }}
                        className="group relative size-14 sm:size-16 shrink-0 overflow-hidden rounded-xl border border-slate-200 bg-slate-100 shadow-2xs cursor-pointer"
                        title="Click to view full size"
                      >
                        <img
                          src={order.receiptImageUrl}
                          alt="Purchase order physical receipt"
                          className="size-full object-cover transition group-hover:scale-105"
                        />
                        <div className="absolute inset-0 flex items-center justify-center bg-black/35 opacity-0 group-hover:opacity-100 transition">
                          <Maximize2 className="size-4 text-white" aria-hidden />
                        </div>
                      </div>

                      <div className="text-xs">
                        <p className="font-semibold text-slate-900">Receipt Attached</p>
                        <p className="text-slate-500 text-[11px]">Physical voucher or paper invoice</p>
                      </div>
                    </div>

                    <div className="flex items-center gap-2">
                      <button
                        type="button"
                        onClick={() => setPreviewModalOpen(true)}
                        className="inline-flex h-8 items-center gap-1 rounded-lg border border-slate-200 bg-white px-2.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs"
                      >
                        <Maximize2 className="size-3.5 text-slate-500" aria-hidden />
                        View Full Size
                      </button>

                      <button
                        type="button"
                        disabled={uploadingReceipt}
                        onClick={() => fileInputRef.current?.click()}
                        className="inline-flex h-8 items-center gap-1 rounded-lg border border-slate-200 bg-white px-2.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 disabled:opacity-60 transition shadow-2xs"
                      >
                        {uploadingReceipt ? (
                          <Loader2 className="size-3.5 animate-spin text-emerald-600" aria-hidden />
                        ) : (
                          <Camera className="size-3.5 text-slate-500" aria-hidden />
                        )}
                        Replace
                      </button>
                    </div>
                  </div>
                ) : (
                  <div
                    onClick={() => {
                      if (!uploadingReceipt) fileInputRef.current?.click()
                    }}
                    role="button"
                    tabIndex={0}
                    onKeyDown={(e) => {
                      if (e.key === ' ' || e.key === 'Enter') {
                        e.preventDefault()
                        if (!uploadingReceipt) fileInputRef.current?.click()
                      }
                    }}
                    className={cn(
                      'group flex flex-col items-center justify-center rounded-xl border-2 border-dashed border-slate-200 bg-slate-50/50 p-4 text-center cursor-pointer hover:border-emerald-500/60 hover:bg-emerald-50/20 transition',
                      uploadingReceipt && 'opacity-60 pointer-events-none',
                    )}
                  >
                    {uploadingReceipt ? (
                      <div className="flex flex-col items-center gap-1.5 py-1">
                        <Loader2 className="size-6 animate-spin text-emerald-600" aria-hidden />
                        <span className="text-xs font-medium text-slate-600">Uploading receipt...</span>
                      </div>
                    ) : (
                      <>
                        <div className="flex size-9 items-center justify-center rounded-xl bg-white border border-slate-200 text-slate-500 shadow-2xs group-hover:text-emerald-600 group-hover:border-emerald-200 transition">
                          <Camera className="size-4" aria-hidden />
                        </div>
                        <p className="mt-2 text-xs font-semibold text-slate-800">
                          Upload Receipt Image
                        </p>
                        <p className="text-[11px] text-slate-400">
                          Take a photo or choose JPG, PNG, WebP (max 10MB)
                        </p>
                      </>
                    )}
                  </div>
                )}
              </div>

              {/* Order Lines Section */}
              <div>
                <div className="mb-2 flex items-center justify-between px-1">
                  <h3 className="text-xs font-semibold uppercase tracking-wider text-slate-500">
                    Order Items ({order.lines.length})
                  </h3>
                </div>

                {/* Mobile View: Clean White Cards */}
                <div className="space-y-2.5 sm:hidden">
                  {order.lines.map((line) => (
                    <div
                      key={line.id}
                      className="rounded-2xl border border-slate-200/80 bg-white p-3.5 shadow-2xs space-y-2"
                    >
                      <div className="flex items-start justify-between gap-2">
                        <div className="min-w-0 flex-1">
                          <p className="font-bold text-sm text-slate-900 leading-snug">
                            {line.tradeName || line.itemName}
                          </p>
                          <p className="mt-0.5 truncate text-xs text-slate-500">
                            {[line.tradeName ? line.itemName : null, line.barcode].filter(Boolean).join(' · ') || '—'}
                          </p>
                        </div>
                        <div className="text-end shrink-0">
                          <span className="text-[10px] uppercase font-semibold text-slate-400 block">Quantity</span>
                          <span className="font-bold tabular-nums text-slate-900 text-sm">
                            {formatDecimal(line.quantity)}
                          </span>
                        </div>
                      </div>

                      <div className="flex items-center justify-between pt-2 border-t border-slate-100 text-xs">
                        <div className="flex items-center gap-1.5">
                          {line.bonus ? (
                            <span className="inline-flex items-center rounded-md bg-emerald-50 px-2 py-0.5 text-xs font-medium text-emerald-700">
                              Bonus: {line.bonus}
                            </span>
                          ) : (
                            <span className="text-slate-400">No bonus</span>
                          )}
                          {line.isReceived && (
                            <span className="inline-flex items-center gap-1 rounded-md bg-emerald-100 px-1.5 py-0.5 text-[10px] font-semibold text-emerald-800">
                              <Check className="size-2.5 stroke-[2.5]" aria-hidden />
                              Received
                            </span>
                          )}
                        </div>
                        <span className="text-[11px] text-slate-400">
                          {line.requestCount} {line.requestCount === 1 ? 'req' : 'reqs'}
                        </span>
                      </div>
                    </div>
                  ))}
                </div>

                {/* Desktop View: Clean Card Table */}
                <div className="hidden sm:block overflow-hidden rounded-xl border border-slate-200 bg-white shadow-2xs">
                  <table className="min-w-full text-start text-sm">
                    <thead className="border-b border-slate-200 bg-slate-50 text-xs font-semibold uppercase tracking-wide text-slate-500">
                      <tr>
                        <th className="px-4 py-2.5">Trade Name</th>
                        <th className="px-4 py-2.5">Item Name</th>
                        <th className="px-4 py-2.5">Barcode</th>
                        <th className="px-4 py-2.5">Bonus</th>
                        <th className="px-4 py-2.5">Status</th>
                        <th className="px-4 py-2.5 text-end">Quantity</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-slate-100">
                      {order.lines.map((line) => (
                        <tr key={line.id} className="hover:bg-slate-50/50 transition-colors">
                          <td className="px-4 py-2.5">
                            <p className="font-bold text-slate-900">{line.tradeName || line.itemName}</p>
                            <span className="text-[11px] text-slate-400">
                              {line.requestCount} {line.requestCount === 1 ? 'request' : 'requests'} consolidated
                            </span>
                          </td>
                          <td className="px-4 py-2.5 text-xs text-slate-500">
                            {line.tradeName ? line.itemName : '—'}
                          </td>
                          <td className="px-4 py-2.5 font-mono text-xs text-slate-600">{line.barcode || '—'}</td>
                          <td className="px-4 py-2.5">
                            {line.bonus ? (
                              <span className="inline-flex items-center rounded-md bg-emerald-50 px-2 py-0.5 text-xs font-medium text-emerald-700">
                                {line.bonus}
                              </span>
                            ) : (
                              <span className="text-slate-400">—</span>
                            )}
                          </td>
                          <td className="px-4 py-2.5">
                            {line.isReceived ? (
                              <span className="inline-flex items-center gap-1 rounded-md bg-emerald-100 px-2 py-0.5 text-xs font-semibold text-emerald-800">
                                <Check className="size-3 stroke-[2.5]" aria-hidden />
                                Received
                              </span>
                            ) : (
                              <span className="inline-flex items-center rounded-md bg-slate-100 px-2 py-0.5 text-xs font-medium text-slate-600">
                                Pending
                              </span>
                            )}
                          </td>
                          <td className="px-4 py-2.5 text-end font-bold tabular-nums text-slate-900">
                            {formatDecimal(line.quantity)}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            </div>

            {/* Modal Footer Actions */}
            <div className="flex items-center justify-end gap-2.5 border-t border-slate-200 px-4 py-3 pb-[max(0.75rem,env(safe-area-inset-bottom))] sm:px-6">
              <button
                type="button"
                onClick={onClose}
                className="h-9 rounded-lg border border-slate-300 bg-white px-4 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition"
              >
                Close
              </button>
              <button
                type="button"
                disabled={exporting}
                onClick={() => void handleExportPdf()}
                className="inline-flex h-9 items-center gap-1.5 rounded-lg bg-emerald-600 px-4 text-xs font-semibold text-white hover:bg-emerald-700 disabled:opacity-60 transition shadow-xs"
              >
                {exporting ? (
                  <Loader2 className="size-3.5 animate-spin" aria-hidden />
                ) : (
                  <FileDown className="size-3.5" aria-hidden />
                )}
                Download PDF
              </button>
            </div>
          </>
        ) : null}
      </div>
    </Modal>

      {previewModalOpen && order?.receiptImageUrl && (
        <Modal
          open={previewModalOpen}
          title={`Receipt — ${order.poNumber}`}
          onClose={() => setPreviewModalOpen(false)}
          size="lg"
        >
          <div className="flex flex-col items-center justify-center p-3 sm:p-5 max-h-[75vh] overflow-auto">
            <img
              src={order.receiptImageUrl}
              alt="Receipt full size"
              className="max-h-[65vh] w-auto max-w-full rounded-xl object-contain shadow-md"
            />
            <div className="mt-4 flex items-center justify-end w-full gap-2 pt-3 border-t border-slate-100">
              <a
                href={order.receiptImageUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex h-8 items-center gap-1.5 rounded-lg border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs"
              >
                <ExternalLink className="size-3.5 text-slate-500" aria-hidden />
                Open in New Tab
              </a>
              <button
                type="button"
                onClick={() => setPreviewModalOpen(false)}
                className="h-8 rounded-lg bg-emerald-600 px-4 text-xs font-semibold text-white hover:bg-emerald-700 transition shadow-xs"
              >
                Done
              </button>
            </div>
          </div>
        </Modal>
      )}
    </>
  )
}
