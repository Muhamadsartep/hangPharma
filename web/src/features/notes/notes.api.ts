import { z } from 'zod'
import { apiFetch, apiJson, toApiError } from '../../lib/api'
import { USER_ROLES } from '../auth/auth.store'

export const noteUserSchema = z.object({
  id: z.string(),
  email: z.string(),
  role: z.enum(USER_ROLES),
})

export const noteSchema = z.object({
  id: z.string(),
  text: z.string(),
  isCompleted: z.boolean(),
  userId: z.string(),
  createdAt: z.string(),
  updatedAt: z.string(),
  user: noteUserSchema.optional(),
})

export type Note = z.infer<typeof noteSchema>

export interface CreateNoteInput {
  text: string
}

export interface UpdateNoteInput {
  text?: string
  isCompleted?: boolean
}

export function listNotes(
  opts: { userId?: string; isCompleted?: boolean; q?: string; signal?: AbortSignal } = {},
): Promise<Note[]> {
  const params = new URLSearchParams()
  if (opts.userId) params.set('userId', opts.userId)
  if (opts.isCompleted !== undefined) params.set('isCompleted', String(opts.isCompleted))
  if (opts.q) params.set('q', opts.q)
  const qs = params.toString() ? `?${params.toString()}` : ''
  return apiJson(`/notes${qs}`, z.array(noteSchema), { signal: opts.signal })
}

export function createNote(input: CreateNoteInput): Promise<Note> {
  return apiJson('/notes', noteSchema, { method: 'POST', body: input })
}

export function updateNote(id: string, input: UpdateNoteInput): Promise<Note> {
  return apiJson(`/notes/${id}`, noteSchema, { method: 'PATCH', body: input })
}

export async function deleteNote(id: string): Promise<void> {
  const res = await apiFetch(`/notes/${id}`, { method: 'DELETE' })
  if (!res.ok) throw await toApiError(res)
}

