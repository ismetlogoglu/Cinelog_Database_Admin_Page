import { Router } from 'express';
import { getDb } from '../db/sqlite.js';
export const genresRouter = Router();
genresRouter.get('/', (_req, res) => {
    const db = getDb();
    const rows = db.prepare('SELECT genre_id, genre_name FROM genres ORDER BY genre_name').all();
    res.json({ data: rows });
});
