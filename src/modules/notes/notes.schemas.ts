import { z } from 'zod';

export const createNoteSchema = z.strictObject({
  text: z.string().trim().min(1, 'Note text cannot be empty').max(5000, 'Note text too long'),
});

export const updateNoteSchema = z
  .strictObject({
    text: z.string().trim().min(1, 'Note text cannot be empty').max(5000, 'Note text too long').optional(),
    isCompleted: z.boolean().optional(),
  })
  .refine((data) => data.text !== undefined || data.isCompleted !== undefined, {
    message: 'Either text or isCompleted must be provided',
  });

export const listNotesQuerySchema = z.strictObject({
  userId: z.string().uuid().optional(),
  isCompleted: z
    .enum(['true', 'false'])
    .transform((v) => v === 'true')
    .optional(),
  q: z
    .string()
    .trim()
    .max(200)
    .optional()
    .transform((v) => (v && v.length > 0 ? v : undefined)),
});

export type CreateNoteInput = z.infer<typeof createNoteSchema>;
export type UpdateNoteInput = z.infer<typeof updateNoteSchema>;
export type ListNotesQuery = z.infer<typeof listNotesQuerySchema>;

