import { createHash } from 'node:crypto';
import { Prisma } from '@prisma/client';
import { withTx } from '../db/client.js';
import { badRequest, unprocessable } from './errors.js';
import { getActor } from './http.js';
const KEY_PATTERN = /^[A-Za-z0-9_-]{16,128}$/;
export const requireIdempotencyKey = (req, res, next) => {
    const key = req.get('Idempotency-Key');
    if (!key || !KEY_PATTERN.test(key)) {
        throw badRequest('IDEMPOTENCY_KEY_REQUIRED', 'Idempotency-Key header (16-128 chars, [A-Za-z0-9_-]) is required');
    }
    res.locals.idempotencyKey = key;
    next();
};
function canonicalize(value) {
    if (Array.isArray(value))
        return value.map(canonicalize);
    if (value !== null && typeof value === 'object') {
        return Object.fromEntries(Object.keys(value)
            .sort()
            .map((k) => [k, canonicalize(value[k])]));
    }
    return value;
}
const hashRequest = (scope, body) => createHash('sha256').update(scope).update('\0').update(JSON.stringify(canonicalize(body))).digest('hex');
/**
 * Runs `fn` and persists its response atomically with the idempotency record in ONE transaction.
 * A concurrent request with the same key blocks on the PK insert until the first commits, then replays.
 * If `fn` throws, everything rolls back and the key stays free for a retry.
 */
export async function runIdempotent(req, res, scope, fn, payload = req.body) {
    const key = res.locals.idempotencyKey;
    if (!key)
        throw new Error('requireIdempotencyKey middleware not mounted');
    const actor = getActor(req);
    const requestHash = hashRequest(scope, payload);
    const outcome = await withTx(async (tx) => {
        const reserved = await tx.idempotencyKey.createMany({
            data: [{ userId: actor.id, key, scope, requestHash }],
            skipDuplicates: true,
        });
        if (reserved.count === 0) {
            const existing = await tx.idempotencyKey.findUnique({
                where: { userId_key: { userId: actor.id, key } },
            });
            if (!existing || existing.responseStatus === null) {
                throw new Error('Idempotency record committed without response');
            }
            if (existing.scope !== scope || existing.requestHash !== requestHash) {
                throw unprocessable('IDEMPOTENCY_KEY_REUSED', 'Idempotency-Key was already used with a different request');
            }
            return { replayed: true, status: existing.responseStatus, body: existing.responseBody };
        }
        const result = await fn(tx);
        const serializedBody = JSON.parse(JSON.stringify(result.body));
        await tx.idempotencyKey.update({
            where: { userId_key: { userId: actor.id, key } },
            data: { responseStatus: result.status, responseBody: serializedBody },
        });
        return { replayed: false, status: result.status, body: result.body };
    });
    if (outcome.replayed)
        res.setHeader('Idempotent-Replayed', 'true');
    res.status(outcome.status).json(outcome.body);
}
