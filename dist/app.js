import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import express, { Router } from 'express';
import helmet from 'helmet';
import cors from 'cors';
import { rateLimit } from 'express-rate-limit';
import { env } from './config/env.js';
import { AppError, errorHandler, notFound } from './lib/errors.js';
import { authenticate } from './middleware/auth.js';
import { authRouter } from './modules/auth/auth.routes.js';
import { invoicesRouter } from './modules/invoices/invoices.routes.js';
import { orderSheetsRouter } from './modules/order-sheets/order-sheets.routes.js';
import { productsRouter } from './modules/products/products.routes.js';
import { purchaseOrdersRouter } from './modules/purchase-orders/purchase-orders.routes.js';
import { purchaseRequestsRouter } from './modules/purchase-requests/purchase-requests.routes.js';
import { specialOrdersRouter } from './modules/special-orders/special-orders.routes.js';
import { suppliersRouter } from './modules/suppliers/suppliers.routes.js';
import { usersRouter } from './modules/users/users.routes.js';
import { notesRouter } from './modules/notes/notes.routes.js';
import { reportsRouter } from './modules/reports/reports.routes.js';
export function createApp() {
    const app = express();
    app.disable('x-powered-by');
    app.set('trust proxy', env.TRUST_PROXY_HOPS);
    // Security Headers via Helmet
    app.use(helmet({
        crossOriginResourcePolicy: { policy: 'cross-origin' },
        contentSecurityPolicy: false,
    }));
    // CORS Policy: restrict origins to trusted app origin and localhost in non-production
    const isDev = env.NODE_ENV !== 'production';
    app.use(cors({
        origin: (origin, callback) => {
            // Allow requests with no origin (e.g. mobile apps, curl, server-to-server)
            if (!origin) {
                return callback(null, true);
            }
            if (origin === env.APP_ORIGIN) {
                return callback(null, true);
            }
            if (isDev && /^https?:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin)) {
                return callback(null, true);
            }
            return callback(new AppError(403, 'CORS_REJECTED', `Origin ${origin} not allowed by CORS`));
        },
        credentials: true,
        methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
        allowedHeaders: ['Content-Type', 'Authorization', 'Idempotency-Key'],
    }));
    // General API Rate Limiting: 1000 requests per 15 minutes per IP (bypassed in test/load-test environments)
    const generalApiLimiter = rateLimit({
        windowMs: 15 * 60_000,
        limit: 1000,
        standardHeaders: 'draft-8',
        legacyHeaders: false,
        skip: (req) => {
            if (process.env.LOAD_TEST === 'true' || env.NODE_ENV === 'test')
                return true;
            if (req.get('X-Internal-Secret') === env.JWT_ACCESS_SECRET)
                return true;
            return false;
        },
        handler: () => {
            throw new AppError(429, 'TOO_MANY_REQUESTS', 'Too many requests from this IP; please try again later');
        },
    });
    app.use('/api', generalApiLimiter);
    app.use(express.json({ limit: '100kb', strict: true, type: 'application/json' }));
    const uploadsDir = path.resolve(process.cwd(), 'uploads');
    if (!fs.existsSync(uploadsDir)) {
        fs.mkdirSync(uploadsDir, { recursive: true });
    }
    app.use('/uploads', express.static(uploadsDir));
    // Frontend static assets (compiled Vite PWA from web/dist)
    const clientDist = fs.existsSync(path.resolve(process.cwd(), 'web/dist'))
        ? path.resolve(process.cwd(), 'web/dist')
        : path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../web/dist');
    const indexHtml = path.join(clientDist, 'index.html');
    if (fs.existsSync(clientDist)) {
        app.use(express.static(clientDist));
    }
    const api = Router();
    api.use('/auth', authRouter);
    const protectedApi = Router();
    protectedApi.use(authenticate);
    protectedApi.use('/products', productsRouter);
    protectedApi.use('/order-sheets', orderSheetsRouter);
    protectedApi.use('/invoices', invoicesRouter);
    protectedApi.use('/special-orders', specialOrdersRouter);
    protectedApi.use('/users', usersRouter);
    protectedApi.use('/suppliers', suppliersRouter);
    protectedApi.use('/purchase-requests', purchaseRequestsRouter);
    protectedApi.use('/purchase-orders', purchaseOrdersRouter);
    protectedApi.use('/notes', notesRouter);
    protectedApi.use('/reports', reportsRouter);
    api.use(protectedApi);
    app.use('/api/v1', api);
    // Fallback route: serve web/dist/index.html so React Router handles client-side routing on page reloads
    app.get('{*splat}', (req, res, next) => {
        if (req.path.startsWith('/api') || req.path.startsWith('/uploads')) {
            return next();
        }
        if (fs.existsSync(indexHtml)) {
            return res.sendFile(indexHtml);
        }
        return next();
    });
    app.use(() => {
        throw notFound('Route');
    });
    app.use(errorHandler);
    return app;
}
