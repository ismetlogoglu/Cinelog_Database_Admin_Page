import compression from 'compression';
import express from 'express';
import helmet from 'helmet';
import morgan from 'morgan';
import path from 'node:path';

import { healthRouter } from './routes/health.js';
import { exampleItemsRouter } from './routes/example-items.js';
import { titlesRouter } from './routes/titles.js';
import { genresRouter } from './routes/genres.js';

export function createApp() {
  const app = express();

  app.set('trust proxy', 1);

  app.use(helmet());
  app.use(compression());

  app.use(express.json({ limit: '1mb' }));
  app.use(morgan('dev'));

  // Main UI (no login)
  app.get('/', (_req, res) => {
    return res.sendFile(path.resolve(process.cwd(), 'public', 'index.html'));
  });

  app.use('/public', express.static(path.resolve(process.cwd(), 'public')));

  app.use('/api/health', healthRouter);
  app.use('/api/example-items', exampleItemsRouter);
  app.use('/api/titles', titlesRouter);
  app.use('/api/genres', genresRouter);

  return app;
}
