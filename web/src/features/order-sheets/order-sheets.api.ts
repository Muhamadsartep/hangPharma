import { z } from 'zod'
import { apiFetch, apiJson, toApiError } from '../../lib/api'
import { OFFLINE_QUEUED_HEADER } from '../../pwa/protocol'

export const ORDER_SHEET_STATUSES = ['pending', 'invoiced', 'shortage'] as const
export type OrderSheetStatus = (typeof ORDER_SHEET_STATUSES)[number]

const creatorSchema = z.object({
  id: z.uuid(),
  email: z.string(),
  role: z.enum(['Admin', 'Pharmacist', 'DataEntry']),
})

export type OrderSheetCreator = z.infer<typeof creatorSchema>

export const orderSheetSchema = z.object({
  id: z.uuid(),
  productId: z.uuid(),
  productSku: z.string(),
  productBarcode: z.string(),
  productItemName: z.string(),
  productTradeName: z.string(),
  productHasIssue: z.boolean().optional(),
  quantity: z.string(),
  unitPrice: z.string(),
  stockSnapshot: z.string(),
  lineTotal: z.string(),
  status: z.enum(ORDER_SHEET_STATUSES),
  notes: z.string().nullable(),
  invoiceId: z.uuid().nullable(),
  createdBy: creatorSchema,
  version: z.number().int(),
  createdAt: z.string(),
  updatedAt: z.string(),
})

export type OrderSheet = z.infer<typeof orderSheetSchema>

const batchResponseSchema = z.object({ items: z.array(orderSheetSchema) })

export const paginationMetaSchema = z.object({
  total: z.number().int().nonnegative(),
  page: z.number().int().positive(),
  limit: z.number().int().positive(),
  totalPages: z.number().int().nonnegative(),
})

export type PaginationMeta = z.infer<typeof paginationMetaSchema>

const orderSheetPageSchema = z
  .object({
    data: z.array(orderSheetSchema).optional(),
    meta: paginationMetaSchema.optional(),
    items: z.array(orderSheetSchema).optional(),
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

export type OrderSheetPage = z.infer<typeof orderSheetPageSchema>

export interface OrderSheetDraftItem {
  productId: string
  quantity: string
  notes?: string
  bonus?: string
}

export type BatchSubmitResult =
  | { kind: 'created'; items: OrderSheet[] }
  | { kind: 'queued'; idempotencyKey: string }

export function listOrderSheets(
  opts: {
    page?: number
    limit?: number
    cursor?: string
    status?: OrderSheetStatus
    createdBy?: string
    signal?: AbortSignal
  } = {},
): Promise<OrderSheetPage> {
  const params = new URLSearchParams({
    page: String(opts.page ?? 1),
    limit: String(opts.limit ?? 25),
  })
  if (opts.cursor) params.set('cursor', opts.cursor)
  if (opts.status) params.set('status', opts.status)
  if (opts.createdBy) params.set('createdBy', opts.createdBy)
  return apiJson(`/order-sheets?${params.toString()}`, orderSheetPageSchema, { signal: opts.signal })
}

const creatorsResponseSchema = z.object({ items: z.array(creatorSchema) })

export async function listPendingCreators(signal?: AbortSignal): Promise<OrderSheetCreator[]> {
  return (await apiJson('/order-sheets/creators', creatorsResponseSchema, { signal })).items
}

const shortageResponseSchema = z.object({ orderSheet: orderSheetSchema })

export async function deleteOrderSheet(id: string, version: number): Promise<void> {
  const res = await apiFetch(`/order-sheets/${id}?version=${version}`, { method: 'DELETE' })
  if (!res.ok) throw await toApiError(res)
}

/** Idempotency key is per row + version, so a retried click cannot move the same line twice. */
export async function moveOrderSheetToShortage(sheet: Pick<OrderSheet, 'id' | 'version'>): Promise<OrderSheet> {
  const { orderSheet } = await apiJson(`/order-sheets/${sheet.id}/shortage`, shortageResponseSchema, {
    method: 'POST',
    body: { version: sheet.version },
    idempotencyKey: `shortage_${sheet.id}_${sheet.version}`,
  })
  return orderSheet
}

/**
 * The caller owns `idempotencyKey` and must reuse it for retries of the SAME draft. Offline, the service
 * worker persists the request and answers 202 + X-Offline-Queued; it replays with the same key later.
 */
export async function submitOrderSheetBatch(
  items: OrderSheetDraftItem[],
  idempotencyKey: string,
): Promise<BatchSubmitResult> {
  const res = await apiFetch('/order-sheets/batch', { method: 'POST', body: { items }, idempotencyKey })
  if (res.status === 202 && res.headers.get(OFFLINE_QUEUED_HEADER) === 'true') return { kind: 'queued', idempotencyKey }
  if (!res.ok) throw await toApiError(res)
  return { kind: 'created', items: batchResponseSchema.parse(await res.json()).items }
}
