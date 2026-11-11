/** Message contract shared by the page and the service worker. Must stay free of DOM/WebWorker-only types. */

export const ORDER_BATCH_PATH = '/api/v1/order-sheets/batch'
export const ORDER_BATCH_QUEUE = 'order-sheet-batches'
export const OFFLINE_QUEUED_HEADER = 'X-Offline-Queued'
export const AUTH_REFRESH_PATH = '/api/v1/auth/refresh'
/** Web Lock shared by every tab and the service worker; refresh-token rotation must never run concurrently. */
export const AUTH_REFRESH_LOCK = 'hp-auth-refresh'

export type PageToSwMessage =
  | { type: 'SKIP_WAITING' }
  | { type: 'REPLAY_ORDER_BATCHES' }
  | { type: 'GET_QUEUE_SIZE' }

export interface ReplayResult {
  idempotencyKey: string
  status: number
  ok: boolean
  /** Server error code for permanent failures (e.g. PRODUCTS_UNAVAILABLE). */
  errorCode: string | null
}

export type SwToPageMessage =
  | { type: 'QUEUE_SIZE'; size: number }
  | { type: 'ORDER_BATCH_QUEUED'; idempotencyKey: string }
  | { type: 'ORDER_BATCH_REPLAYED'; result: ReplayResult }
  | { type: 'REPLAY_BLOCKED'; reason: 'NO_SESSION' }

export interface QueuedBatchMetadata {
  userId: string
  idempotencyKey: string
}

export function isSwToPageMessage(value: unknown): value is SwToPageMessage {
  return (
    typeof value === 'object' &&
    value !== null &&
    'type' in value &&
    typeof value.type === 'string' &&
    ['QUEUE_SIZE', 'ORDER_BATCH_QUEUED', 'ORDER_BATCH_REPLAYED', 'REPLAY_BLOCKED'].includes(value.type)
  )
}

export function isPageToSwMessage(value: unknown): value is PageToSwMessage {
  return (
    typeof value === 'object' &&
    value !== null &&
    'type' in value &&
    typeof value.type === 'string' &&
    ['SKIP_WAITING', 'REPLAY_ORDER_BATCHES', 'GET_QUEUE_SIZE'].includes(value.type)
  )
}
