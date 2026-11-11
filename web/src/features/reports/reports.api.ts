import { z } from 'zod'
import { apiJson } from '../../lib/api'

export const reportKpisSchema = z.object({
  totalProducts: z.number().int().nonnegative(),
  totalSuppliers: z.number().int().nonnegative(),
  totalPurchaseOrders: z.number().int().nonnegative(),
  pendingShortages: z.number().int().nonnegative(),
  completedOrders: z.number().int().nonnegative(),
})
export type ReportKpis = z.infer<typeof reportKpisSchema>

export const topProductItemSchema = z.object({
  itemId: z.string(),
  itemName: z.string(),
  tradeName: z.string().nullable().optional(),
  totalQuantity: z.number().nonnegative(),
  orderCount: z.number().int().nonnegative(),
})
export type TopProductItem = z.infer<typeof topProductItemSchema>
export const topProductsSchema = z.array(topProductItemSchema)

export const poStatusBreakdownItemSchema = z.object({
  status: z.enum(['PENDING', 'PARTIAL', 'COMPLETED']),
  label: z.string(),
  count: z.number().int().nonnegative(),
  percentage: z.number().nonnegative(),
})
export type PoStatusBreakdownItem = z.infer<typeof poStatusBreakdownItemSchema>

export const poStatusDistributionSchema = z.object({
  counts: z.object({
    PENDING: z.number().int().nonnegative(),
    PARTIAL: z.number().int().nonnegative(),
    COMPLETED: z.number().int().nonnegative(),
  }),
  total: z.number().int().nonnegative(),
  breakdown: z.array(poStatusBreakdownItemSchema),
})
export type PoStatusDistribution = z.infer<typeof poStatusDistributionSchema>

export const supplierStatItemSchema = z.object({
  supplierId: z.string(),
  supplierName: z.string(),
  poCount: z.number().int().nonnegative(),
  percentage: z.number().nonnegative(),
})
export type SupplierStatItem = z.infer<typeof supplierStatItemSchema>
export const supplierStatsSchema = z.array(supplierStatItemSchema)

export function getReportKpis(opts?: { signal?: AbortSignal }): Promise<ReportKpis> {
  return apiJson('/reports/kpis', reportKpisSchema, { signal: opts?.signal })
}

export function getTopProducts(opts?: { signal?: AbortSignal }): Promise<TopProductItem[]> {
  return apiJson('/reports/top-products', topProductsSchema, { signal: opts?.signal })
}

export function getPoStatusDistribution(opts?: { signal?: AbortSignal }): Promise<PoStatusDistribution> {
  return apiJson('/reports/po-status', poStatusDistributionSchema, { signal: opts?.signal })
}

export function getSupplierStats(opts?: { signal?: AbortSignal }): Promise<SupplierStatItem[]> {
  return apiJson('/reports/supplier-stats', supplierStatsSchema, { signal: opts?.signal })
}

