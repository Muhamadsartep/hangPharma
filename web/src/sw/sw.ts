/// <reference lib="webworker" />
import { Queue } from 'workbox-background-sync'
import { clientsClaim } from 'workbox-core'
import { cleanupOutdatedCaches, createHandlerBoundToURL, precacheAndRoute, type PrecacheEntry } from 'workbox-precaching'
import { NavigationRoute, registerRoute } from 'workbox-routing'
import {
  AUTH_REFRESH_LOCK,
  AUTH_REFRESH_PATH,
  isPageToSwMessage,
  OFFLINE_QUEUED_HEADER,
  ORDER_BATCH_PATH,
  ORDER_BATCH_QUEUE,
  type QueuedBatchMetadata,
  type SwToPageMessage,
} from '../pwa/protocol'

declare const self: ServiceWorkerGlobalScope & { __WB_MANIFEST: Array<PrecacheEntry | string> }

type QueueEntry = NonNullable<Awaited<ReturnType<Queue['shiftRequest']>>>

const RETENTION_MINUTES = 7 * 24 * 60

clientsClaim()
precacheAndRoute(self.__WB_MANIFEST)
cleanupOutdatedCaches()
registerRoute(new NavigationRoute(createHandlerBoundToURL('/index.html'), { denylist: [/^\/api\//] }))

/*
 * Custom replay instead of Workbox's BackgroundSyncPlugin: the stock replayer treats ANY HTTP response
 * (including 401) as success and drops the entry. Access tokens live 15 minutes, so every batch queued
 * longer than that would be silently lost. Here the Authorization header is stripped before persisting
 * (no tokens in IndexedDB) and a fresh token is minted at replay time via the httpOnly refresh cookie.
 */
const queue = new Queue(ORDER_BATCH_QUEUE, {
  maxRetentionTime: RETENTION_MINUTES,
  onSync: () => replayQueue(),
})

function jsonResponse(status: number, body: unknown, headers: Record<string, string> = {}): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store', ...headers },
  })
}

async function broadcast(message: SwToPageMessage): Promise<void> {
  const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true })
  for (const client of windows) client.postMessage(message)
}

const broadcastQueueSize = async (): Promise<void> => broadcast({ type: 'QUEUE_SIZE', size: await queue.size() })

/** Unverified decode, used only to bind a queued entry to its author. The server re-authenticates on replay. */
function userIdFromAuthorization(header: string | null): string | null {
  const payload = /^Bearer [^.]+\.([^.]+)\.[^.]+$/.exec(header ?? '')?.[1]
  if (!payload) return null
  try {
    const base64 = payload.replace(/-/g, '+').replace(/_/g, '/')
    const claims: unknown = JSON.parse(atob(base64.padEnd(Math.ceil(base64.length / 4) * 4, '=')))
    return typeof claims === 'object' && claims !== null && 'sub' in claims && typeof claims.sub === 'string'
      ? claims.sub
      : null
  } catch {
    return null
  }
}

function parseMetadata(value: unknown): QueuedBatchMetadata | null {
  if (typeof value !== 'object' || value === null) return null
  if (!('userId' in value) || !('idempotencyKey' in value)) return null
  const { userId, idempotencyKey } = value
  return typeof userId === 'string' && typeof idempotencyKey === 'string' ? { userId, idempotencyKey } : null
}

registerRoute(
  ({ url, request }) => url.origin === self.location.origin && url.pathname === ORDER_BATCH_PATH && request.method === 'POST',
  async ({ request }) => {
    const backup = request.clone()
    try {
      return await fetch(request)
    } catch (err) {
      if (err instanceof DOMException && err.name === 'AbortError') throw err

      const idempotencyKey = backup.headers.get('Idempotency-Key')
      const userId = userIdFromAuthorization(backup.headers.get('Authorization'))
      if (!idempotencyKey || !userId) {
        return jsonResponse(503, {
          error: { code: 'OFFLINE_NOT_QUEUEABLE', message: 'Offline and the request lacks an Idempotency-Key or session' },
        })
      }

      const headers = new Headers(backup.headers)
      headers.delete('Authorization')
      const metadata: QueuedBatchMetadata = { userId, idempotencyKey }
      await queue.pushRequest({
        request: new Request(backup.url, {
          method: 'POST',
          headers,
          body: await backup.arrayBuffer(),
          credentials: 'same-origin',
        }),
        metadata,
      })

      await broadcast({ type: 'ORDER_BATCH_QUEUED', idempotencyKey })
      await broadcastQueueSize()
      return jsonResponse(202, { queued: true, idempotencyKey }, { [OFFLINE_QUEUED_HEADER]: 'true' })
    }
  },
  'POST',
)

interface SwSession {
  accessToken: string
  userId: string
}

function isSessionPayload(value: unknown): value is { accessToken: string; user: { id: string } } {
  if (typeof value !== 'object' || value === null) return false
  if (!('accessToken' in value) || typeof value.accessToken !== 'string') return false
  if (!('user' in value) || typeof value.user !== 'object' || value.user === null) return false
  return 'id' in value.user && typeof value.user.id === 'string'
}

/** Same Web Lock as the page: rotation from the SW and from tabs is strictly serialised. */
async function refreshSession(): Promise<SwSession | null> {
  const run = async (): Promise<SwSession | null> => {
    const res = await fetch(AUTH_REFRESH_PATH, {
      method: 'POST',
      credentials: 'same-origin',
      headers: { Accept: 'application/json' },
    })
    if (res.status === 401 || res.status === 403) return null
    if (!res.ok) throw new Error(`Refresh failed with HTTP ${res.status}`)
    const body: unknown = await res.json()
    if (!isSessionPayload(body)) throw new Error('Malformed refresh response')
    return { accessToken: body.accessToken, userId: body.user.id }
  }
  return 'locks' in navigator ? navigator.locks.request(AUTH_REFRESH_LOCK, run) : run()
}

const isRetryableStatus = (status: number): boolean =>
  status === 401 || status === 408 || status === 425 || status === 429 || status >= 500

async function errorCodeOf(res: Response): Promise<string | null> {
  try {
    const body: unknown = await res.json()
    if (typeof body === 'object' && body !== null && 'error' in body) {
      const error: unknown = body.error
      if (typeof error === 'object' && error !== null && 'code' in error && typeof error.code === 'string') return error.code
    }
  } catch {
    /* non-JSON error body */
  }
  return null
}

/**
 * Throws to signal "retry later" (Workbox re-registers the sync tag). Entries belonging to a different
 * user than the current session are held back, never submitted under the wrong identity.
 */
async function replayEntries(): Promise<void> {
  if ((await queue.size()) === 0) return

  const session = await refreshSession()
  if (!session) {
    await broadcast({ type: 'REPLAY_BLOCKED', reason: 'NO_SESSION' })
    throw new Error('Replay blocked: no active session')
  }

  const heldBack: QueueEntry[] = []
  try {
    for (let entry = await queue.shiftRequest(); entry; entry = await queue.shiftRequest()) {
      const metadata = parseMetadata(entry.metadata)
      if (!metadata) continue
      if (metadata.userId !== session.userId) {
        heldBack.push(entry)
        continue
      }

      const headers = new Headers(entry.request.headers)
      headers.set('Authorization', `Bearer ${session.accessToken}`)

      let res: Response
      try {
        res = await fetch(new Request(entry.request.clone(), { headers }))
      } catch (err) {
        await queue.unshiftRequest(entry)
        throw err
      }

      if (isRetryableStatus(res.status)) {
        await queue.unshiftRequest(entry)
        throw new Error(`Replay deferred: HTTP ${res.status}`)
      }

      await broadcast({
        type: 'ORDER_BATCH_REPLAYED',
        result: {
          idempotencyKey: metadata.idempotencyKey,
          status: res.status,
          ok: res.ok,
          errorCode: res.ok ? null : await errorCodeOf(res),
        },
      })
    }
  } finally {
    for (const entry of heldBack) await queue.pushRequest(entry)
    await broadcastQueueSize()
  }
}

let replaying: Promise<void> | null = null
function replayQueue(): Promise<void> {
  replaying ??= replayEntries().finally(() => {
    replaying = null
  })
  return replaying
}

self.addEventListener('message', (event) => {
  const data: unknown = event.data
  if (!isPageToSwMessage(data)) return
  switch (data.type) {
    case 'SKIP_WAITING':
      void self.skipWaiting()
      break
    case 'REPLAY_ORDER_BATCHES':
      event.waitUntil(replayQueue().catch(() => undefined))
      break
    case 'GET_QUEUE_SIZE':
      event.waitUntil(broadcastQueueSize())
      break
  }
})
