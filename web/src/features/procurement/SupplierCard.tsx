import { FileText, Loader2, Printer, Truck, X } from 'lucide-react'
import { useState } from 'react'
import { formatDecimal } from '../../lib/decimal'
import { StockBadge } from '../products/StockBadge'
import type { PurchaseRequest } from './procurement.api'

interface SupplierCardProps {
  supplier: {
    id: string
    name: string
    contactInfo?: string | null
    address?: string | null
  }
  items: PurchaseRequest[]
  note?: string
  onUnassignItem: (requestId: string) => void
  onUpdateNote: (note: string) => void
  onPrint: () => void
  onCreatePo: () => void
  isSubmitting?: boolean
}

export function SupplierCard({
  supplier,
  items,
  note = '',
  onUnassignItem,
  onUpdateNote,
  onPrint,
  onCreatePo,
  isSubmitting = false,
}: SupplierCardProps) {
  const [editingNote, setEditingNote] = useState(false)
  const [draftNote, setDraftNote] = useState(note)

  const handleSaveNote = () => {
    onUpdateNote(draftNote.trim())
    setEditingNote(false)
  }

  const handleCancelNote = () => {
    setDraftNote(note)
    setEditingNote(false)
  }

  return (
    <article className="flex flex-col justify-between rounded-2xl border border-slate-200/80 bg-white p-4 sm:p-5 shadow-sm transition hover:border-slate-300">
      <div>
        {/* Card Header */}
        <div className="flex items-start justify-between gap-3">
          <div className="min-w-0 flex-1">
            <h3 className="truncate text-base font-semibold text-slate-900" title={supplier.name}>
              {supplier.name}
            </h3>
            {(supplier.contactInfo || supplier.address) && (
              <p className="mt-0.5 truncate text-xs text-slate-500">
                {[supplier.contactInfo, supplier.address].filter(Boolean).join(' · ')}
              </p>
            )}
          </div>
          <span className="inline-flex shrink-0 items-center rounded-full border border-emerald-200 bg-emerald-50 px-2.5 py-0.5 text-xs font-semibold text-emerald-800">
            {items.length} {items.length === 1 ? 'item' : 'items'}
          </span>
        </div>

        {/* Assigned Items List */}
        <div className="my-3.5 overflow-hidden rounded-xl border border-slate-100 bg-slate-50/60">
          {items.length === 0 ? (
            <div className="p-4 text-center text-xs text-slate-400">
              No assigned items
            </div>
          ) : (
            <div className="divide-y divide-slate-100 max-h-72 overflow-y-auto">
              {items.map((item) => (
                <div key={item.id} className="flex items-start justify-between gap-3 p-3 hover:bg-white/70 transition">
                  <div className="min-w-0 flex-1">
                    <p
                      className="truncate text-sm font-bold text-slate-900"
                      title={item.productTradeName || item.productItemName}
                    >
                      {item.productTradeName || item.productItemName}
                    </p>
                    <p className="mt-0.5 text-xs text-slate-500">
                      {[item.productTradeName ? item.productItemName : null, item.productBarcode]
                        .filter(Boolean)
                        .join(' · ')}
                    </p>
                    <div className="mt-1 flex items-center gap-2">
                      <StockBadge stock={item.productStock} productId={item.productId} />
                    </div>
                  </div>

                  <div className="flex shrink-0 items-center gap-3">
                    <div className="text-end">
                      <span className="text-xs text-slate-400 block font-normal">Qty</span>
                      <span className="text-sm font-bold tabular-nums text-slate-900">
                        {formatDecimal(item.quantity)}
                      </span>
                    </div>

                    <button
                      type="button"
                      onClick={() => onUnassignItem(item.id)}
                      title="Unassign item"
                      aria-label={`Unassign ${item.productItemName}`}
                      className="rounded-md p-1 text-slate-400 hover:bg-red-50 hover:text-red-600 transition"
                    >
                      <X className="size-4" aria-hidden />
                    </button>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Note / Remarks Area */}
        {editingNote ? (
          <div className="mb-3 space-y-2 rounded-xl border border-slate-200 bg-slate-50/50 p-2.5">
            <label htmlFor={`note-${supplier.id}`} className="block text-xs font-semibold uppercase tracking-wide text-slate-500">
              Remarks
            </label>
            <textarea
              id={`note-${supplier.id}`}
              value={draftNote}
              onChange={(e) => setDraftNote(e.target.value)}
              maxLength={2000}
              placeholder="Remarks..."
              className="block w-full rounded-lg border border-slate-300 bg-white p-2 text-xs text-slate-900 outline-none focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
              rows={2}
            />
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={handleCancelNote}
                className="h-7 rounded-md border border-slate-200 bg-white px-2.5 text-xs font-medium text-slate-600 hover:bg-slate-50"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={handleSaveNote}
                className="h-7 rounded-md bg-emerald-600 px-3 text-xs font-semibold text-white hover:bg-emerald-700"
              >
                Save
              </button>
            </div>
          </div>
        ) : note.trim() ? (
          <div className="mb-3 flex items-start justify-between gap-2 rounded-xl border border-amber-200/80 bg-amber-50/70 p-2.5 text-xs text-amber-900">
            <div className="flex items-start gap-1.5 min-w-0 flex-1">
              <FileText className="mt-0.5 size-3.5 shrink-0 text-amber-700" aria-hidden />
              <p className="line-clamp-2 text-xs leading-relaxed" title={note}>
                {note}
              </p>
            </div>
            <button
              type="button"
              onClick={() => {
                setDraftNote(note)
                setEditingNote(true)
              }}
              className="shrink-0 text-xs font-semibold text-amber-800 hover:underline"
            >
              Edit
            </button>
          </div>
        ) : null}
      </div>

      {/* Card Footer Actions */}
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2.5 border-t border-slate-100 pt-3.5">
        <div className="grid grid-cols-2 sm:flex sm:items-center gap-2">
          <button
            type="button"
            onClick={onPrint}
            disabled={items.length === 0}
            className="inline-flex h-9 sm:h-8 items-center justify-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-700 hover:bg-slate-50 hover:border-slate-300 disabled:opacity-50 transition shadow-2xs"
            title="Print specific order list for this supplier"
          >
            <Printer className="size-3.5 text-slate-500" aria-hidden />
            Print
          </button>

          <button
            type="button"
            onClick={() => {
              setDraftNote(note)
              setEditingNote((prev) => !prev)
            }}
            className="inline-flex h-9 sm:h-8 items-center justify-center gap-1.5 rounded-xl border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-700 hover:bg-slate-50 hover:border-slate-300 transition shadow-2xs"
            title="Add or edit remarks for this supplier"
          >
            <FileText className="size-3.5 text-slate-500" aria-hidden />
            {note ? 'Edit Note' : 'Note'}
          </button>
        </div>

        <button
          type="button"
          disabled={isSubmitting || items.length === 0}
          onClick={onCreatePo}
          className="w-full sm:w-auto inline-flex h-9 sm:h-8 items-center justify-center gap-1.5 rounded-xl bg-emerald-600 px-4 text-xs font-semibold text-white hover:bg-emerald-700 disabled:opacity-50 transition shadow-xs"
        >
          {isSubmitting ? (
            <Loader2 className="size-3.5 animate-spin" aria-hidden />
          ) : (
            <Truck className="size-3.5" aria-hidden />
          )}
          Create PO
        </button>
      </div>
    </article>
  )
}

