import { Building2, Check, Plus, Search } from 'lucide-react'
import { useMemo, useState } from 'react'
import { Modal } from '../../components/Modal'
import { formatDecimal } from '../../lib/decimal'
import type { SupplierOption } from '../suppliers/suppliers.api'
import type { PurchaseRequest } from './procurement.api'

interface AssignSupplierModalProps {
  open: boolean
  onClose: () => void
  request: PurchaseRequest | null
  currentSupplierId?: string
  suppliers: SupplierOption[]
  onAssign: (requestId: string, supplierId: string) => void
  onOpenAddSupplier?: () => void
}

export function AssignSupplierModal({
  open,
  onClose,
  request,
  currentSupplierId,
  suppliers,
  onAssign,
  onOpenAddSupplier,
}: AssignSupplierModalProps) {
  const [search, setSearch] = useState('')

  const filteredSuppliers = useMemo(() => {
    const q = search.trim().toLowerCase()
    if (!q) return suppliers
    return suppliers.filter((s) => s.name.toLowerCase().includes(q))
  }, [suppliers, search])

  if (!request) return null

  return (
    <Modal open={open} title="Assign Supplier" onClose={onClose}>
      <div className="flex flex-col p-4 sm:p-5">
        {/* Item Summary Banner */}
        <div className="mb-4 rounded-xl border border-slate-200 bg-slate-50/80 p-3.5">
          <div className="flex items-start justify-between gap-3">
            <div className="min-w-0 flex-1">
              <span className="text-xs font-semibold uppercase tracking-wider text-slate-500">Shortage Item</span>
              <p className="truncate text-sm font-bold text-slate-900 mt-0.5">
                {request.productTradeName || request.productItemName}
              </p>
              <p className="text-xs text-slate-500">
                {[request.productTradeName ? request.productItemName : null, request.productBarcode]
                  .filter(Boolean)
                  .join(' · ')}
              </p>
            </div>
            <div className="text-end shrink-0">
              <span className="text-xs text-slate-500">Quantity</span>
              <p className="text-sm font-bold tabular-nums text-slate-900">{formatDecimal(request.quantity)}</p>
            </div>
          </div>
        </div>

        {/* Search Input */}
        <div className="mb-3 flex items-center gap-2">
          <div className="relative flex-1">
            <Search className="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-slate-400" />
            <input
              type="text"
              autoFocus
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search supplier..."
              className="h-10 w-full rounded-lg border border-slate-300 bg-white pl-9 pr-3 text-sm outline-none focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20"
            />
          </div>
          {onOpenAddSupplier && (
            <button
              type="button"
              onClick={onOpenAddSupplier}
              title="Add new supplier"
              className="inline-flex h-10 items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3 text-xs font-semibold text-slate-700 hover:bg-slate-50 shrink-0"
            >
              <Plus className="size-3.5" />
              New
            </button>
          )}
        </div>

        {/* Supplier List */}
        <div className="max-h-64 overflow-y-auto rounded-xl border border-slate-200 divide-y divide-slate-100">
          {filteredSuppliers.length === 0 ? (
            <div className="p-6 text-center text-xs text-slate-400">
              {suppliers.length === 0 ? 'No suppliers found.' : 'No matching suppliers.'}
            </div>
          ) : (
            filteredSuppliers.map((sup) => {
              const isSelected = sup.id === currentSupplierId
              return (
                <button
                  key={sup.id}
                  type="button"
                  onClick={() => {
                    onAssign(request.id, sup.id)
                    onClose()
                  }}
                  className={`flex w-full items-center justify-between gap-3 p-3 text-start transition hover:bg-slate-50 ${
                    isSelected ? 'bg-emerald-50/70 font-semibold text-emerald-950' : 'text-slate-800'
                  }`}
                >
                  <div className="flex items-center gap-2.5 min-w-0">
                    <Building2 className={`size-4 shrink-0 ${isSelected ? 'text-emerald-600' : 'text-slate-400'}`} />
                    <span className="truncate text-sm">{sup.name}</span>
                  </div>
                  {isSelected && <Check className="size-4 shrink-0 text-emerald-600" />}
                </button>
              )
            })
          )}
        </div>

        {/* Footer */}
        <div className="mt-4 flex justify-end">
          <button
            type="button"
            onClick={onClose}
            className="h-9 rounded-lg border border-slate-200 bg-white px-4 text-xs font-semibold text-slate-700 hover:bg-slate-50"
          >
            Cancel
          </button>
        </div>
      </div>
    </Modal>
  )
}

