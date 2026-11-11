import { z } from 'zod'
import { apiFetch, apiJson, toApiError } from '../../lib/api'

export const supplierSchema = z.object({
  id: z.uuid(),
  name: z.string(),
  contactInfo: z.string().nullable(),
  address: z.string().nullable(),
  version: z.number().int(),
  createdAt: z.string(),
  updatedAt: z.string(),
})

export type Supplier = z.infer<typeof supplierSchema>

const supplierPageSchema = z.object({
  items: z.array(supplierSchema),
  nextCursor: z.string().nullable(),
})

export type SupplierPage = z.infer<typeof supplierPageSchema>

const supplierOptionSchema = z.object({ id: z.uuid(), name: z.string() })
export type SupplierOption = z.infer<typeof supplierOptionSchema>

const importSummarySchema = z.object({
  totalRows: z.number().int().nonnegative(),
  inserted: z.number().int().nonnegative(),
  skippedExisting: z.number().int().nonnegative(),
  skippedInFile: z.number().int().nonnegative(),
})

export type SupplierImportSummary = z.infer<typeof importSummarySchema>

export interface SupplierInput {
  name: string
  contactInfo?: string | null
  address?: string | null
}

export function listSuppliers(
  opts: { q?: string; limit?: number; cursor?: string; signal?: AbortSignal } = {},
): Promise<SupplierPage> {
  const params = new URLSearchParams({ limit: String(opts.limit ?? 50) })
  if (opts.q) params.set('q', opts.q)
  if (opts.cursor) params.set('cursor', opts.cursor)
  return apiJson(`/suppliers?${params.toString()}`, supplierPageSchema, { signal: opts.signal })
}

export function listSupplierOptions(signal?: AbortSignal): Promise<SupplierOption[]> {
  return apiJson('/suppliers/options', z.object({ items: z.array(supplierOptionSchema) }), { signal }).then(
    (body) => body.items,
  )
}

export function createSupplier(input: SupplierInput, idempotencyKey: string): Promise<Supplier> {
  return apiJson('/suppliers', supplierSchema, { method: 'POST', body: input, idempotencyKey })
}

export function updateSupplier(id: string, input: Partial<SupplierInput> & { version: number }): Promise<Supplier> {
  return apiJson(`/suppliers/${id}`, supplierSchema, { method: 'PATCH', body: input })
}

export async function deleteSupplier(id: string, version: number): Promise<void> {
  const res = await apiFetch(`/suppliers/${id}?version=${version}`, { method: 'DELETE' })
  if (!res.ok) throw await toApiError(res)
}

export function importSuppliersExcel(file: File, idempotencyKey: string): Promise<SupplierImportSummary> {
  const body = new FormData()
  body.append('file', file)
  return apiJson('/suppliers/import', importSummarySchema, { method: 'POST', body, idempotencyKey })
}
