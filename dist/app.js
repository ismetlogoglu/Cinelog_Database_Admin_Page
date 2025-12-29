import compression from 'compression';
import cors from 'cors';
import express from 'express';
import helmet from 'helmet';
import morgan from 'morgan';
import { healthRouter } from './routes/health.js';
import { exampleItemsRouter } from './routes/example-items.js';
export function createApp() {
    const app = express();
    app.set('trust proxy', 1);
    app.use(helmet());
    app.use(cors());
    app.use(compression());
    app.use(express.json({ limit: '1mb' }));
    app.use(morgan('dev'));
    app.get('/', (_req, res) => {
        res.type('text/plain').send('DB Admin Panel API is running');
    });
    app.use('/api/health', healthRouter);
    app.use('/api/example-items', exampleItemsRouter);
    return app;
}
