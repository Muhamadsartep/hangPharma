import { hash, verify } from '@node-rs/argon2';

/** Argon2id hashing with OWASP-recommended parameters (19 MiB memory, 3 iterations, 1 lane). */
const ARGON2_OPTIONS = {
  memoryCost: 19_456,
  timeCost: 3,
  parallelism: 1,
} as const;

export const hashPassword = (password: string): Promise<string> => hash(password, ARGON2_OPTIONS);

let dummyHash: Promise<string> | null = null;

/**
 * Constant-work verification: unknown users are checked against a dummy hash so response timing
 * does not reveal whether an email exists.
 */
export async function verifyPassword(storedHash: string | null, password: string): Promise<boolean> {
  dummyHash ??= hashPassword('hp-timing-equalizer');
  const target = storedHash ?? (await dummyHash);
  try {
    const ok = await verify(target, password);
    return storedHash !== null && ok;
  } catch {
    return false;
  }
}
