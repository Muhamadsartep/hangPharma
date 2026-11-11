import { env } from '../../config/env.js';
import { REFRESH_TOKEN_PATTERN } from './tokens.js';
export const REFRESH_COOKIE = 'hp_rt';
const REFRESH_COOKIE_PATH = '/api/v1/auth';
const baseOptions = {
    httpOnly: true,
    secure: env.NODE_ENV === 'production',
    sameSite: 'strict',
    path: REFRESH_COOKIE_PATH,
};
export function setRefreshCookie(res, token, expiresAt) {
    res.cookie(REFRESH_COOKIE, token, { ...baseOptions, expires: expiresAt });
}
export function clearRefreshCookie(res) {
    res.clearCookie(REFRESH_COOKIE, baseOptions);
}
/** Minimal parser: avoids pulling cookie-parser for a single, strictly-formatted cookie. */
export function readRefreshCookie(req) {
    const header = req.headers.cookie;
    if (!header)
        return null;
    for (const part of header.split(';')) {
        const eq = part.indexOf('=');
        if (eq === -1)
            continue;
        if (part.slice(0, eq).trim() !== REFRESH_COOKIE)
            continue;
        const value = part.slice(eq + 1).trim();
        return REFRESH_TOKEN_PATTERN.test(value) ? value : null;
    }
    return null;
}
