import { z } from 'zod'
import { apiJson } from '../../lib/api'

export const SPECIAL_ORDER_STATUSES = ['PENDING', 'SOURCING', 'ORDERED', 'RESOLVED'] as const
export type SpecialOrderStatus = (typeof SPECIAL_ORDER_STATUSES)[number]

const creatorSchema = z.object({
  id: z.uuid(),
  email: z.string(),
  role: z.enum(['Admin', 'Pharmacist', 'DataEntry']),
})

export const specialOrderSchema = z.object({
  id: z.uuid(),
  itemName: z.string(),
  notes: z.string().nullable().optional(),
  status: z.enum(SPECIAL_ORDER_STATUSES),
  createdBy: creatorSchema.nullable().optional(),
  createdAt: z.string(),
  updatedAt: z.string(),
})

export type SpecialOrder = z.infer<typeof specialOrderSchema>

const specialOrdersResponseSchema = z.object({
  items: z.array(specialOrderSchema),
})

export function listSpecialOrders(
  opts: { status?: SpecialOrderStatus; q?: string; signal?: AbortSignal } = {},
): Promise<SpecialOrder[]> {
  const params = new URLSearchParams()
  if (opts.status) params.set('status', opts.status)
  if (opts.q) params.set('q', opts.q)
  const qs = params.toString() ? `?${params.toString()}` : ''
  return apiJson(`/special-orders${qs}`, specialOrdersResponseSchema, { signal: opts.signal }).then((r) => r.items)
}

export function createSpecialOrder(input: { itemName: string; notes?: string }): Promise<SpecialOrder> {
  return apiJson('/special-orders', specialOrderSchema, { method: 'POST', body: input })
}

export function updateSpecialOrderStatus(id: string, status: SpecialOrderStatus): Promise<SpecialOrder> {
  return apiJson(`/special-orders/${id}/status`, specialOrderSchema, { method: 'PATCH', body: { status } })
}

export function updateSpecialOrder(
  id: string,
  input: { itemName?: string; notes?: string; status?: SpecialOrderStatus },
): Promise<SpecialOrder> {
  return apiJson(`/special-orders/${id}`, specialOrderSchema, { method: 'PATCH', body: input })
}

export function deleteSpecialOrder(id: string): Promise<{ success: boolean }> {
  return apiJson(`/special-orders/${id}`, z.object({ success: z.boolean() }), { method: 'DELETE' })
}
