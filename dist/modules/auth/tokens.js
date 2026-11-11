import { createHash, randomBytes } from 'node:crypto';
import { errors as joseErrors, jwtVerify, SignJWT } from 'jose';
import { z } from 'zod';
import { env } from '../../config/env.js';
import { USER_ROLES } from '../../db/types.js';
const ISSUER = 'hang-pharma-api';
const AUDIENCE = 'hang-pharma-web';
const ALG = 'HS256';
const accessKey = new TextEncoder().encode(env.JWT_ACCESS_SECRET);
const claimsSchema = z.object({
    sub: z.uuid(),
    role: z.enum(USER_ROLES),
});
export async function signAccessToken(claims) {
    const token = await new SignJWT({ role: claims.role })
        .setProtectedHeader({ alg: ALG, typ: 'JWT' })
        .setSubject(claims.sub)
        .setIssuer(ISSUER)
        .setAudience(AUDIENCE)
        .setIssuedAt()
        .setExpirationTime(`${env.ACCESS_TOKEN_TTL_SECONDS}s`)
        .sign(accessKey);
    return { token, expiresIn: env.ACCESS_TOKEN_TTL_SECONDS };
}
/** Returns null for any invalid/expired/forged token; never throws on bad input. */
export async function verifyAccessToken(token) {
    try {
        const { payload } = await jwtVerify(token, accessKey, {
            issuer: ISSUER,
            audience: AUDIENCE,
            algorithms: [ALG],
            clockTolerance: 5,
        });
        const parsed = claimsSchema.safeParse(payload);
        return parsed.success ? parsed.data : null;
    }
    catch (err) {
        if (err instanceof joseErrors.JOSEError)
            return null;
        throw err;
    }
}
export const generateRefreshToken = () => randomBytes(32).toString('base64url');
export const hashRefreshToken = (raw) => createHash('sha256').update(raw).digest('hex');
export const REFRESH_TOKEN_PATTERN = /^[A-Za-z0-9_-]{43}$/;
