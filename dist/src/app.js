import compression from 'compression';
import cors from 'cors';
import express from 'express';
import helmet from 'helmet';
import morgan from 'morgan';
import path from 'node:path';
import { randomBytes, timingSafeEqual } from 'node:crypto';
import { healthRouter } from './routes/health.js';
import { exampleItemsRouter } from './routes/example-items.js';
import { titlesRouter } from './routes/titles.js';
import { genresRouter } from './routes/genres.js';
function parseCookies(cookieHeader) {
    const cookies = {};
    if (!cookieHeader)
        return cookies;
    const parts = cookieHeader.split(';');
    for (const part of parts) {
        const idx = part.indexOf('=');
        if (idx === -1)
            continue;
        const key = part.slice(0, idx).trim();
        const val = part.slice(idx + 1).trim();
        cookies[key] = decodeURIComponent(val);
    }
    return cookies;
}
function constantTimeEquals(a, b) {
    const ab = Buffer.from(a);
    const bb = Buffer.from(b);
    if (ab.length !== bb.length)
        return false;
    return timingSafeEqual(ab, bb);
}
const SESSION_COOKIE = 'admin_session';
export function createApp() {
    const app = express();
    app.set('trust proxy', 1);
    app.use(helmet());
    app.use(cors());
    app.use(compression());
    app.use(express.json({ limit: '1mb' }));
    app.use(morgan('dev'));
    const adminUsername = process.env.ADMIN_USERNAME ?? 'admin';
    const adminPassword = process.env.ADMIN_PASSWORD ?? 'admin123';
    const sessionToken = process.env.ADMIN_SESSION_TOKEN ?? randomBytes(24).toString('hex');
    function requireAuth(req, res, next) {
        const cookies = parseCookies(req.headers.cookie);
        if (cookies[SESSION_COOKIE] && constantTimeEquals(cookies[SESSION_COOKIE], sessionToken))
            return next();
        return res.status(401).json({ error: 'Unauthorized' });
    }
    app.post('/api/auth/login', (req, res) => {
        const { username, password } = (req.body ?? {});
        if (typeof username !== 'string' || typeof password !== 'string') {
            return res.status(400).json({ error: 'Invalid credentials payload' });
        }
        if (username === adminUsername && password === adminPassword) {
            res.setHeader('Set-Cookie', `${SESSION_COOKIE}=${encodeURIComponent(sessionToken)}; Path=/; HttpOnly; SameSite=Lax`);
            return res.json({ ok: true });
        }
        return res.status(401).json({ error: 'Invalid username or password' });
    });
    app.post('/api/auth/logout', (_req, res) => {
        res.setHeader('Set-Cookie', `${SESSION_COOKIE}=; Path=/; Max-Age=0; HttpOnly; SameSite=Lax`);
        return res.json({ ok: true });
    });
    // Serve login page publicly
    app.get('/login', (_req, res) => {
        res.sendFile(path.resolve(process.cwd(), 'public', 'login.html'));
    });
    app.get('/', (_req, res) => {
        res.sendFile(path.resolve(process.cwd(), 'public', 'index.html'));
    });
    app.use('/public', express.static(path.resolve(process.cwd(), 'public')));
    // UI gating: if not logged in, redirect to /login
    app.use((req, res, next) => {
        if (req.path === '/login' ||
            req.path.startsWith('/public') ||
            req.path.startsWith('/api/auth') ||
            req.path.startsWith('/api/health'))
            return next();
        const cookies = parseCookies(req.headers.cookie);
        if (cookies[SESSION_COOKIE] && constantTimeEquals(cookies[SESSION_COOKIE], sessionToken))
            return next();
        if (req.path === '/' || req.headers.accept?.includes('text/html'))
            return res.redirect('/login');
        return res.status(401).json({ error: 'Unauthorized' });
    });
    app.use('/api/health', healthRouter);
    app.use('/api/example-items', exampleItemsRouter);
    app.use('/api/titles', requireAuth, titlesRouter);
    app.use('/api/genres', requireAuth, genresRouter);
    return app;
}
