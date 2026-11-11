import { z } from 'zod'
import { apiFetch, apiJson, toApiError } from '../../lib/api'
import { USER_ROLES, type UserRole } from '../auth/auth.store'

export const staffUserSchema = z.object({
  id: z.uuid(),
  email: z.string(),
  role: z.enum(USER_ROLES),
  permissions: z.array(z.string()).default([]),
  version: z.number().int(),
  createdAt: z.string(),
  updatedAt: z.string(),
})

export type StaffUser = z.infer<typeof staffUserSchema>

const userPageSchema = z.object({
  items: z.array(staffUserSchema),
  nextCursor: z.string().nullable(),
})

export type UserPage = z.infer<typeof userPageSchema>

export interface CreateUserInput {
  email: string
  password: string
  role: UserRole
  permissions?: string[]
}

export interface UpdateUserInput {
  version: number
  email?: string
  role?: UserRole
  password?: string
  permissions?: string[]
}

export function listUsers(
  opts: { q?: string; limit?: number; cursor?: string; signal?: AbortSignal } = {},
): Promise<UserPage> {
  const params = new URLSearchParams({ limit: String(opts.limit ?? 50) })
  if (opts.q) params.set('q', opts.q)
  if (opts.cursor) params.set('cursor', opts.cursor)
  return apiJson(`/users?${params.toString()}`, userPageSchema, { signal: opts.signal })
}

export function createUser(input: CreateUserInput, idempotencyKey: string): Promise<StaffUser> {
  return apiJson('/users', staffUserSchema, { method: 'POST', body: input, idempotencyKey })
}

export function updateUser(id: string, input: UpdateUserInput): Promise<StaffUser> {
  return apiJson(`/users/${id}`, staffUserSchema, { method: 'PATCH', body: input })
}

export function updateUserPermissions(
  id: string,
  version: number,
  permissions: string[],
): Promise<StaffUser> {
  return apiJson(`/users/${id}/permissions`, staffUserSchema, {
    method: 'PATCH',
    body: { version, permissions },
  })
}

export async function deleteUser(id: string, version: number): Promise<void> {
  const res = await apiFetch(`/users/${id}?version=${version}`, { method: 'DELETE' })
  if (!res.ok) throw await toApiError(res)
}
