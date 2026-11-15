import { z } from 'zod'
import { apiJson, newIdempotencyKey } from '../../lib/api'

export const productSchema = z.object({
  id: z.uuid(),
  barcode: z.string().nullable().optional(),
  itemName: z.string(),
  tradeName: z.string().nullable().optional(),
  bonus: z.string().nullable().optional(),
  stock: z.string(),
  version: z.number().int(),
  hasIssue: z.boolean().default(false),
  createdAt: z.string(),
  updatedAt: z.string(),
})

export type Product = z.infer<typeof productSchema>

export const paginationMetaSchema = z.object({
  total: z.number().int().nonnegative(),
  page: z.number().int().positive(),
  limit: z.number().int().positive(),
  totalPages: z.number().int().nonnegative(),
})

export type PaginationMeta = z.infer<typeof paginationMetaSchema>

const productPageSchema = z
  .object({
    data: z.array(productSchema).optional(),
    meta: paginationMetaSchema.optional(),
    items: z.array(productSchema).optional(),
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

export type ProductPage = z.infer<typeof productPageSchema>

export interface ProductSearchFilters {
  q?: string
  itemName?: string
  tradeName?: string
  barcode?: string
}

export interface NewProductInput {
  itemName: string
  stock?: string
  tradeName?: string | null
  barcode?: string | null
  bonus?: string | null
}

const importSummarySchema = z.object({
  inserted: z.number().int().nonnegative(),
  updated: z.number().int().nonnegative(),
  total: z.number().int().nonnegative(),
})

export type ImportSummary = z.infer<typeof importSummarySchema>

const barcodeListSchema = z.object({ items: z.array(productSchema) })

export function searchProducts(
  filters: ProductSearchFilters,
  opts: { page?: number; limit?: number; cursor?: string; signal?: AbortSignal } = {},
): Promise<ProductPage> {
  if (filters.barcode && !filters.q && !filters.itemName && !filters.tradeName && !opts.cursor && !opts.page) {
    const params = new URLSearchParams({ barcode: filters.barcode })
    return apiJson(`/products/by-barcode?${params.toString()}`, barcodeListSchema, { signal: opts.signal }).then(
      (body) => ({
        data: body.items,
        items: body.items,
        total: body.items.length,
        page: 1,
        limit: body.items.length,
        totalPages: 1,
        nextCursor: null,
        meta: {
          total: body.items.length,
          page: 1,
          limit: body.items.length,
          totalPages: 1,
        },
      }),
    )
  }
  const params = new URLSearchParams({
    page: String(opts.page ?? 1),
    limit: String(opts.limit ?? 25),
  })
  if (filters.q) params.set('q', filters.q)
  if (filters.itemName) params.set('itemName', filters.itemName)
  if (filters.tradeName) params.set('tradeName', filters.tradeName)
  if (filters.barcode) params.set('barcode', filters.barcode)
  if (opts.cursor) params.set('cursor', opts.cursor)
  return apiJson(`/products?${params.toString()}`, productPageSchema, { signal: opts.signal })
}

export function getProduct(id: string, signal?: AbortSignal): Promise<Product> {
  return apiJson(`/products/${id}`, productSchema, { signal })
}

export interface UpdateProductInput {
  itemName?: string
  stock?: string
  tradeName?: string | null
  barcode?: string | null
  bonus?: string | null
  version?: number
}

export function updateProduct(id: string, input: UpdateProductInput): Promise<Product> {
  return apiJson(`/products/${id}`, productSchema, { method: 'PATCH', body: input })
}

export function updateProductStock(id: string, stock: string): Promise<Product> {
  return updateProduct(id, { stock })
}

export function createProduct(input: NewProductInput, idempotencyKey: string): Promise<Product> {
  return apiJson('/products', productSchema, { method: 'POST', body: input, idempotencyKey })
}

export function importProductsExcel(file: File, idempotencyKey = newIdempotencyKey()): Promise<ImportSummary> {
  const body = new FormData()
  body.append('file', file)
  return apiJson('/products/import', importSummarySchema, { method: 'POST', body, idempotencyKey })
}

export function toggleProductIssue(id: string, hasIssue?: boolean): Promise<Product> {
  return apiJson(`/products/${id}/issue`, productSchema, {
    method: 'PATCH',
    body: typeof hasIssue === 'boolean' ? { hasIssue } : undefined,
  })
}
