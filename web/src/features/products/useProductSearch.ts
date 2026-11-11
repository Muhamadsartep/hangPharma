import { useCallback, useEffect, useState } from 'react'
import { ApiError, NetworkError } from '../../lib/api'
import { searchProducts, type Product, type ProductSearchFilters } from './products.api'

const CACHE_TTL_MS = 30_000
const CACHE_MAX_ENTRIES = 50
const cache = new Map<string, { at: number; items: Product[] }>()

export const productSearchKey = (filters: ProductSearchFilters): string =>
  `${filters.q ?? ''}\u0000${filters.itemName ?? ''}\u0000${filters.tradeName ?? ''}\u0000${filters.barcode ?? ''}`

function peekCache(key: string): Product[] | null {
  const hit = cache.get(key)
  return hit && Date.now() - hit.at <= CACHE_TTL_MS ? hit.items : null
}

function writeCache(key: string, items: Product[]): void {
  cache.delete(key)
  cache.set(key, { at: Date.now(), items })
  if (cache.size > CACHE_MAX_ENTRIES) {
    const oldest = cache.keys().next().value
    if (oldest !== undefined) cache.delete(oldest)
  }
}

export const invalidateProductSearchCache = (): void => cache.clear()

export interface ProductSearchState {
  status: 'loading' | 'success' | 'error'
  items: Product[]
  error: string | null
}

interface Settled {
  requestKey: string
  items: Product[]
  error: string | null
}

const errorMessage = (err: unknown): string =>
  err instanceof NetworkError
    ? 'Offline: product search needs a connection.'
    : err instanceof ApiError
      ? err.message
      : 'Search failed.'

/**
 * LRU-cached, abortable search. Filters are AND-combined. Superseded requests are aborted;
 * while a new query loads, the previous results stay visible to avoid layout flicker.
 */
export function useProductSearch(
  itemName: string,
  tradeName: string,
  barcode = '',
  q = '',
  enabled = true,
): ProductSearchState & { reload: () => void } {
  const [reloadToken, setReloadToken] = useState(0)
  const [settled, setSettled] = useState<Settled | null>(null)
  const cacheKey = productSearchKey({ q, itemName, tradeName, barcode })
  const requestKey = `${reloadToken}:${cacheKey}`
  const cached = enabled ? peekCache(cacheKey) : null

  useEffect(() => {
    if (!enabled) return
    if (peekCache(cacheKey)) return
    const controller = new AbortController()
    const key = `${reloadToken}:${cacheKey}`
    const filters: ProductSearchFilters = {
      ...(q ? { q } : {}),
      ...(itemName ? { itemName } : {}),
      ...(tradeName ? { tradeName } : {}),
      ...(barcode ? { barcode } : {}),
    }

    searchProducts(filters, { signal: controller.signal })
      .then((page) => {
        writeCache(cacheKey, page.items)
        setSettled({ requestKey: key, items: page.items, error: null })
      })
      .catch((err: unknown) => {
        if (controller.signal.aborted) return
        setSettled({ requestKey: key, items: [], error: errorMessage(err) })
      })

    return () => controller.abort()
  }, [barcode, cacheKey, enabled, itemName, q, tradeName, reloadToken])

  const reload = useCallback(() => {
    cache.delete(cacheKey)
    setReloadToken((n) => n + 1)
  }, [cacheKey])

  if (!enabled) return { status: 'success', items: [], error: null, reload }
  if (cached) return { status: 'success', items: cached, error: null, reload }
  if (settled?.requestKey === requestKey) {
    return settled.error
      ? { status: 'error', items: [], error: settled.error, reload }
      : { status: 'success', items: settled.items, error: null, reload }
  }
  return { status: 'loading', items: settled?.items ?? [], error: null, reload }
}
