import { z } from 'zod'
import { apiJson } from '../../lib/api'
import { USER_ROLES } from '../auth/auth.store'

const actorSchema = z.object({
  id: z.uuid(),
  email: z.string(),
  role: z.enum(USER_ROLES),
})

export const PURCHASE_REQUEST_STATUSES = ['Pending', 'Ordered', 'Cancelled'] as const
export type PurchaseRequestStatus = (typeof PURCHASE_REQUEST_STATUSES)[number]

export const purchaseRequestSchema = z.object({
  id: z.uuid(),
  productId: z.uuid(),
  productSku: z.string(),
  productBarcode: z.string(),
  productItemName: z.string(),
  productTradeName: z.string(),
  productBonus: z.string().nullable().optional(),
  productStock: z.string(),
  quantity: z.string(),
  notes: z.string().nullable(),
  status: z.enum(PURCHASE_REQUEST_STATUSES),
  purchaseOrderId: z.uuid().nullable(),
  requestedBy: actorSchema,
  version: z.number().int(),
  createdAt: z.string(),
  updatedAt: z.string(),
})

export type PurchaseRequest = z.infer<typeof purchaseRequestSchema>

export const paginationMetaSchema = z.object({
  total: z.number().int().nonnegative(),
  page: z.number().int().positive(),
  limit: z.number().int().positive(),
  totalPages: z.number().int().nonnegative(),
})

export type PaginationMeta = z.infer<typeof paginationMetaSchema>

const purchaseRequestPageSchema = z
  .object({
    data: z.array(purchaseRequestSchema).optional(),
    meta: paginationMetaSchema.optional(),
    items: z.array(purchaseRequestSchema).optional(),
    total: z.number().int().nonnegative().optional().default(0),
    page: z.number().int().positive().optional().default(1),
    limit: z.number().int().positive().optional().default(50),
    totalPages: z.number().int().nonnegative().optional().default(0),
    nextCursor: z.string().nullable().optional(),
  })
  .transform((val) => {
    const items = val.data ?? val.items ?? []
    const total = val.meta?.total ?? val.total ?? 0
    const page = val.meta?.page ?? val.page ?? 1
    const limit = val.meta?.limit ?? val.limit ?? 50
    const totalPages =
      val.meta?.totalPages ?? val.totalPages ?? (limit > 0 ? Math.ceil(total / limit) : 0)
    return {
      data: items,
      items,
      meta: { total, page, limit, totalPages },
      total,
      page,
      limit,
      totalPages,
      nextCursor: val.nextCursor ?? null,
    }
  })

export type PurchaseRequestPage = z.infer<typeof purchaseRequestPageSchema>

export const PO_STATUSES = ['PENDING', 'PARTIAL', 'COMPLETED'] as const
export type POStatus = (typeof PO_STATUSES)[number]

export const purchaseOrderSchema = z.object({
  id: z.uuid(),
  series: z.string(),
  sequence: z.number().int(),
  poNumber: z.string(),
  status: z.enum(PO_STATUSES).default('PENDING'),
  receiptImageUrl: z.string().nullable().optional(),
  sourceReceiptNo: z.string().nullable().optional(),
  supplierId: z.uuid(),
  supplierName: z.string(),
  supplierContact: z.string().nullable(),
  supplierAddress: z.string().nullable(),
  notes: z.string().nullable(),
  lineCount: z.number().int(),
  createdBy: actorSchema,
  createdAt: z.string(),
})

export type PurchaseOrder = z.infer<typeof purchaseOrderSchema>

export const purchaseOrderLineSchema = z.object({
  id: z.uuid(),
  productId: z.uuid(),
  sku: z.string().nullable().optional(),
  barcode: z.string().nullable().optional(),
  itemName: z.string(),
  tradeName: z.string().nullable().optional(),
  bonus: z.string().nullable().optional(),
  quantity: z.string(),
  requestCount: z.number().int(),
  isReceived: z.boolean().default(false),
})

export const purchaseOrderDetailSchema = purchaseOrderSchema.extend({
  lines: z.array(purchaseOrderLineSchema),
})

export type PurchaseOrderDetail = z.infer<typeof purchaseOrderDetailSchema>

const purchaseOrderPageSchema = z
  .object({
    data: z.array(purchaseOrderSchema).optional(),
    meta: paginationMetaSchema.optional(),
    items: z.array(purchaseOrderSchema).optional(),
    total: z.number().int().nonnegative().optional().default(0),
    page: z.number().int().positive().optional().default(1),
    limit: z.number().int().positive().optional().default(25),
    totalPages: z.number().int().nonnegative().optional().default(0),
    nextCursor: z.string().nullable().optional(),
  })
  .transform((val) => {
    const items = val.data ?? val.items ?? []
    const total = val.meta?.total ?? val.total ?? 0
    const page = val.meta?.page ?? val.page ?? 1
    const limit = val.meta?.limit ?? val.limit ?? 25
    const totalPages =
      val.meta?.totalPages ?? val.totalPages ?? (limit > 0 ? Math.ceil(total / limit) : 0)
    return {
      data: items,
      items,
      meta: { total, page, limit, totalPages },
      total,
      page,
      limit,
      totalPages,
      nextCursor: val.nextCursor ?? null,
    }
  })

export type PurchaseOrderPage = z.infer<typeof purchaseOrderPageSchema>

export function listPurchaseRequests(
  opts: {
    status?: PurchaseRequestStatus
    mine?: boolean
    limit?: number
    cursor?: string
    from?: string
    to?: string
    signal?: AbortSignal
  } = {},
): Promise<PurchaseRequestPage> {
  const params = new URLSearchParams({ limit: String(opts.limit ?? 50) })
  if (opts.status) params.set('status', opts.status)
  if (opts.mine) params.set('mine', 'true')
  if (opts.cursor) params.set('cursor', opts.cursor)
  if (opts.from) params.set('from', opts.from)
  if (opts.to) params.set('to', opts.to)
  return apiJson(`/purchase-requests?${params.toString()}`, purchaseRequestPageSchema, { signal: opts.signal })
}

export function createPurchaseRequest(
  input: { productId: string; quantity: string; notes?: string },
  idempotencyKey: string,
): Promise<PurchaseRequest> {
  return apiJson('/purchase-requests', purchaseRequestSchema, { method: 'POST', body: input, idempotencyKey })
}

export function cancelPurchaseRequest(id: string, version: number): Promise<PurchaseRequest> {
  return apiJson(`/purchase-requests/${id}?version=${version}`, purchaseRequestSchema, { method: 'DELETE' })
}

export function listPurchaseOrders(
  opts: {
    page?: number
    limit?: number
    tab?: 'PENDING' | 'COMPLETED'
    status?: POStatus
    cursor?: string
    from?: string
    to?: string
    signal?: AbortSignal
  } = {},
): Promise<PurchaseOrderPage> {
  const params = new URLSearchParams({
    page: String(opts.page ?? 1),
    limit: String(opts.limit ?? 25),
  })
  if (opts.tab) params.set('tab', opts.tab)
  if (opts.status) params.set('status', opts.status)
  if (opts.cursor) params.set('cursor', opts.cursor)
  if (opts.from) params.set('from', opts.from)
  if (opts.to) params.set('to', opts.to)
  return apiJson(`/purchase-orders?${params.toString()}`, purchaseOrderPageSchema, { signal: opts.signal })
}

export function getPurchaseOrder(id: string): Promise<PurchaseOrderDetail> {
  return apiJson(`/purchase-orders/${id}`, purchaseOrderDetailSchema)
}

export function createPurchaseOrder(
  input: { supplierId: string; requestIds: string[]; notes?: string },
  idempotencyKey: string,
): Promise<PurchaseOrderDetail> {
  return apiJson('/purchase-orders', purchaseOrderDetailSchema, { method: 'POST', body: input, idempotencyKey })
}

export function receivePurchaseOrderLine(
  poId: string,
  input: { lineId: string; isReceived: boolean; sourceReceiptNo?: string | null },
): Promise<PurchaseOrderDetail> {
  return apiJson(`/purchase-orders/${poId}/receive-line`, purchaseOrderDetailSchema, {
    method: 'PATCH',
    body: input,
  })
}

export function updatePurchaseOrderSourceReceipt(
  poId: string,
  sourceReceiptNo: string | null,
): Promise<PurchaseOrderDetail> {
  return apiJson(`/purchase-orders/${poId}/source-receipt`, purchaseOrderDetailSchema, {
    method: 'PATCH',
    body: { sourceReceiptNo },
  })
}

export function uploadPurchaseOrderReceipt(poId: string, file: File): Promise<PurchaseOrderDetail> {
  const formData = new FormData()
  formData.append('receipt', file)
  return apiJson(`/purchase-orders/${poId}/receipt`, purchaseOrderDetailSchema, {
    method: 'POST',
    body: formData,
  })
}

export function deletePurchaseOrderReceipt(poId: string): Promise<PurchaseOrderDetail> {
  return apiJson(`/purchase-orders/${poId}/receipt`, purchaseOrderDetailSchema, {
    method: 'DELETE',
  })
}
