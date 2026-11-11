import { z } from 'zod'

export const API_BASE = '/api/v1'

export class ApiError extends Error {
  readonly status: number
  readonly code: string
  readonly details: unknown

  constructor(status: number, code: string, message: string, details?: unknown) {
    super(message)
    this.name = 'ApiError'
    this.status = status
    this.code = code
    this.details = details
  }
}

export class NetworkError extends Error {
  constructor() {
    super('Network unavailable')
    this.name = 'NetworkError'
  }
}

const errorBodySchema = z.object({
  error: z.object({ code: z.string(), message: z.string(), details: z.unknown().optional() }),
})

export async function toApiError(res: Response): Promise<ApiError> {
  const body: unknown = await res.json().catch(() => null)
  const parsed = errorBodySchema.safeParse(body)
  return parsed.success
    ? new ApiError(res.status, parsed.data.error.code, parsed.data.error.message, parsed.data.error.details)
    : new ApiError(res.status, 'HTTP_ERROR', `Request failed with status ${res.status}`)
}

/** Injected by the auth store to avoid a store <-> client import cycle. */
interface AuthBinding {
  /** Valid (non-expired) access token, or null. */
  getToken: () => string | null
  /** Last token even if expired; lets the service worker bind offline-queued requests to their author. */
  getStaleToken: () => string | null
  refresh: () => Promise<string | null>
}

let auth: AuthBinding = { getToken: () => null, getStaleToken: () => null, refresh: async () => null }
export const bindAuth = (binding: AuthBinding): void => {
  auth = binding
}

export interface ApiRequestOptions {
  method?: 'GET' | 'POST' | 'PATCH' | 'DELETE'
  body?: unknown
  idempotencyKey?: string
  signal?: AbortSignal
}

async function send(path: string, opts: ApiRequestOptions, token: string | null): Promise<Response> {
  const headers = new Headers({ Accept: 'application/json' })
  const isForm = typeof FormData !== 'undefined' && opts.body instanceof FormData
  if (opts.body !== undefined && !isForm) headers.set('Content-Type', 'application/json')
  if (opts.idempotencyKey) headers.set('Idempotency-Key', opts.idempotencyKey)
  if (token) headers.set('Authorization', `Bearer ${token}`)
  try {
    return await fetch(`${API_BASE}${path}`, {
      method: opts.method ?? 'GET',
      headers,
      body: opts.body === undefined ? undefined : isForm ? (opts.body as FormData) : JSON.stringify(opts.body),
      credentials: 'same-origin',
      signal: opts.signal,
    })
  } catch (err) {
    if (err instanceof DOMException && err.name === 'AbortError') throw err
    throw new NetworkError()
  }
}

/**
 * Authenticated request. Refreshes up-front if the token is missing/expired, and once more on a 401
 * (e.g. role change or server-side revocation) before giving up.
 */
export async function apiFetch(path: string, opts: ApiRequestOptions = {}): Promise<Response> {
  const token = auth.getToken() ?? (await auth.refresh()) ?? auth.getStaleToken()
  const res = await send(path, opts, token)
  if (res.status !== 401) return res
  const fresh = await auth.refresh()
  if (!fresh) return res
  return send(path, opts, fresh)
}

export async function apiJson<T>(path: string, schema: z.ZodType<T>, opts: ApiRequestOptions = {}): Promise<T> {
  const res = await apiFetch(path, opts)
  if (!res.ok) throw await toApiError(res)
  return schema.parse(await res.json())
}

export const newIdempotencyKey = (): string => crypto.randomUUID()
