import { Prisma } from '@prisma/client';
import { ZodError } from 'zod';
export class AppError extends Error {
    status;
    code;
    details;
    constructor(status, code, message, details) {
        super(message);
        this.status = status;
        this.code = code;
        this.details = details;
        this.name = 'AppError';
    }
}
export const badRequest = (code, message, details) => new AppError(400, code, message, details);
export const unauthorized = () => new AppError(401, 'UNAUTHENTICATED', 'Authentication required');
export const forbidden = () => new AppError(403, 'FORBIDDEN', 'Insufficient permissions');
export const notFound = (entity) => new AppError(404, 'NOT_FOUND', `${entity} not found`);
export const conflict = (code, message, details) => new AppError(409, code, message, details);
export const unprocessable = (code, message, details) => new AppError(422, code, message, details);
function findPgError(err) {
    let current = err;
    for (let depth = 0; depth < 6 && current !== null && typeof current === 'object'; depth++) {
        const candidate = current;
        if (typeof candidate.code === 'string' && /^[0-9A-Z]{5}$/.test(candidate.code)) {
            return {
                code: candidate.code,
                constraint: typeof candidate.constraint === 'string' ? candidate.constraint : undefined,
            };
        }
        if (candidate.meta && typeof candidate.meta === 'object') {
            const meta = candidate.meta;
            if (typeof meta.code === 'string' && /^[0-9A-Z]{5}$/.test(meta.code)) {
                return { code: meta.code };
            }
            if (meta.driverAdapterError && typeof meta.driverAdapterError === 'object') {
                const inner = findPgError(meta.driverAdapterError);
                if (inner)
                    return inner;
            }
        }
        current = candidate.cause;
    }
    return null;
}
function fromPrismaKnownError(err) {
    const innerPg = findPgError(err);
    if (innerPg) {
        const mapped = fromPgError(innerPg);
        if (mapped)
            return mapped;
    }
    switch (err.code) {
        case 'P2002':
            return conflict('UNIQUE_VIOLATION', 'Resource already exists', { target: err.meta?.target });
        case 'P2003':
            return conflict('FOREIGN_KEY_VIOLATION', 'Referenced resource is missing or in use', {
                field: err.meta?.field_name,
            });
        case 'P2020':
            return unprocessable('NUMERIC_OVERFLOW', 'Numeric value out of range');
        case 'P2034':
            return new AppError(503, 'TRANSACTION_CONFLICT', 'Concurrent transaction conflict; retry');
        case 'P2024':
            return new AppError(503, 'QUERY_TIMEOUT', 'Database operation timed out');
        default:
            return null;
    }
}
function fromPgError(pgErr) {
    switch (pgErr.code) {
        case '23505':
            return conflict('UNIQUE_VIOLATION', 'Resource already exists', { constraint: pgErr.constraint });
        case '23503':
            return conflict('FOREIGN_KEY_VIOLATION', 'Referenced resource is missing or in use', {
                constraint: pgErr.constraint,
            });
        case '23514':
            return unprocessable('CHECK_VIOLATION', 'Data violates a domain constraint', { constraint: pgErr.constraint });
        case '22003':
            return unprocessable('NUMERIC_OVERFLOW', 'Numeric value out of range');
        case '55P03':
            return conflict('RESOURCE_LOCKED', 'Resource is being modified by another request; retry');
        case '40001':
        case '40P01':
            return new AppError(503, 'TRANSACTION_CONFLICT', 'Concurrent transaction conflict; retry');
        case '57014':
            return new AppError(503, 'QUERY_TIMEOUT', 'Database operation timed out');
        default:
            return null;
    }
}
export const errorHandler = (err, _req, res, _next) => {
    let appErr = null;
    if (err instanceof AppError)
        appErr = err;
    else if (err instanceof ZodError) {
        appErr = badRequest('VALIDATION_FAILED', 'Invalid request payload', err.issues);
    }
    else if (err instanceof SyntaxError && 'body' in err) {
        appErr = badRequest('MALFORMED_JSON', 'Malformed JSON body');
    }
    else if (err instanceof Prisma.PrismaClientKnownRequestError) {
        appErr = fromPrismaKnownError(err);
    }
    else {
        const pgErr = findPgError(err);
        if (pgErr)
            appErr = fromPgError(pgErr);
    }
    if (!appErr) {
        console.error(err);
        res.status(500).json({ error: { code: 'INTERNAL', message: 'Internal server error' } });
        return;
    }
    if (appErr.status === 503)
        res.setHeader('Retry-After', '1');
    res.status(appErr.status).json({
        error: { code: appErr.code, message: appErr.message, ...(appErr.details === undefined ? {} : { details: appErr.details }) },
    });
};
