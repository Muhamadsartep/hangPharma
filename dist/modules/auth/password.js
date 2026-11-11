import { hash, verify } from '@node-rs/argon2';
/** Argon2id hashing with OWASP-recommended parameters (19 MiB memory, 3 iterations, 1 lane). */
const ARGON2_OPTIONS = {
    memoryCost: 19_456,
    timeCost: 3,
    parallelism: 1,
};
export const hashPassword = (password) => hash(password, ARGON2_OPTIONS);
let dummyHash = null;
/**
 * Constant-work verification: unknown users are checked against a dummy hash so response timing
 * does not reveal whether an email exists.
 */
export async function verifyPassword(storedHash, password) {
    dummyHash ??= hashPassword('hp-timing-equalizer');
    const target = storedHash ?? (await dummyHash);
    try {
        const ok = await verify(target, password);
        return storedHash !== null && ok;
    }
    catch {
        return false;
    }
}
