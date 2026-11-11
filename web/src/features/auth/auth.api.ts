import { z } from 'zod'
import { API_BASE, NetworkError, toApiError } from '../../lib/api'

export const USER_ROLES = ['Admin', 'Pharmacist', 'DataEntry'] as const

export const sessionSchema = z.object({
  accessToken: z.string().min(1),
  expiresIn: z.number().int().positive(),
  user: z.object({
    id: z.uuid(),
    email: z.string(),
    role: z.enum(USER_ROLES),
    permissions: z.array(z.string()).default([]),
  }),
})

export type SessionResponse = z.infer<typeof sessionSchema>

export interface Credentials {
  email: string
  password: string
}

async function post(path: string, body?: unknown): Promise<Response> {
  try {
    return await fetch(`${API_BASE}/auth${path}`, {
      method: 'POST',
      credentials: 'same-origin',
      headers: body === undefined ? { Accept: 'application/json' } : { Accept: 'application/json', 'Content-Type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
    })
  } catch {
    throw new NetworkError()
  }
}

export async function loginRequest(credentials: Credentials): Promise<SessionResponse> {
  const res = await post('/login', credentials)
  if (!res.ok) throw await toApiError(res)
  return sessionSchema.parse(await res.json())
}

/** Returns null when the session is gone (401); throws on network/server faults so callers can retry. */
export async function refreshRequest(): Promise<SessionResponse | null> {
  const res = await post('/refresh')
  if (res.status === 401 || res.status === 403) return null
  if (!res.ok) throw await toApiError(res)
  return sessionSchema.parse(await res.json())
}

export async function logoutRequest(): Promise<void> {
  const res = await post('/logout')
  if (!res.ok && res.status !== 401) throw await toApiError(res)
}
