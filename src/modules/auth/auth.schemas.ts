import { z } from 'zod';

export const loginSchema = z.strictObject({
  email: z.string().trim().email().max(254).transform((e) => e.toLowerCase()),
  password: z.string().min(1).max(1024),
});

export type LoginInput = z.infer<typeof loginSchema>;
