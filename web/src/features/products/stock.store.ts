import { create } from 'zustand'
import { getProduct, updateProductStock } from './products.api'

interface StockStore {
  /** Map of productId -> current database stock value */
  stocks: Record<string, string>
  setStock: (productId: string, stock: string) => void
  refreshStock: (productId: string) => Promise<string | null>
  updateStock: (productId: string, newStock: string) => Promise<string>
}

let channel: BroadcastChannel | null = null
try {
  if (typeof window !== 'undefined' && 'BroadcastChannel' in window) {
    channel = new BroadcastChannel('hp_stock_sync')
  }
} catch {
  // BroadcastChannel unavailable or restricted
}

export const useStockStore = create<StockStore>((set, get) => {
  // Listen for broadcasted stock updates from other tabs
  if (channel) {
    channel.onmessage = (event: MessageEvent<{ productId?: string; stock?: string }>) => {
      const { productId, stock } = event.data || {}
      if (productId && stock !== undefined) {
        set((state) => ({
          stocks: { ...state.stocks, [productId]: stock },
        }))
      }
    }
  }

  return {
    stocks: {},

    setStock: (productId, stock) => {
      set((state) => ({
        stocks: { ...state.stocks, [productId]: stock },
      }))
      try {
        channel?.postMessage({ productId, stock })
      } catch {
        // channel error ignored
      }
    },

    refreshStock: async (productId) => {
      try {
        const product = await getProduct(productId)
        get().setStock(product.id, product.stock)
        return product.stock
      } catch {
        return null
      }
    },

    updateStock: async (productId, newStock) => {
      get().setStock(productId, newStock)
      try {
        const product = await updateProductStock(productId, newStock)
        get().setStock(product.id, product.stock)
        return product.stock
      } catch (err) {
        void get().refreshStock(productId)
        throw err
      }
    },
  }
})

