import type { PurchaseRequestStatus } from './procurement.api'

export const REQUEST_BADGE: Record<PurchaseRequestStatus, string> = {
  Pending: 'bg-amber-50 text-amber-800',
  Ordered: 'bg-emerald-50 text-emerald-800',
  Cancelled: 'bg-slate-100 text-slate-600',
}
