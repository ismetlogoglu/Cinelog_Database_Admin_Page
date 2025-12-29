import { Router } from 'express';
import { z } from 'zod';
import { getDb } from '../db/sqlite.js';
export const titlesRouter = Router();
const querySchema = z.object({
    q: z.string().trim().min(1).optional(),
    genreId: z.coerce.number().int().positive().optional(),
    minAvgRating: z.coerce.number().min(0).max(10).optional(),
    maxAvgRating: z.coerce.number().min(0).max(10).optional(),
    type: z.enum(['movie', 'series']).optional(),
    sort: z.enum(['newest', 'oldest', 'rating_desc', 'rating_asc', 'name_asc']).optional(),
    page: z.coerce.number().int().min(1).optional().default(1),
    pageSize: z.coerce.number().int().min(1).max(100).optional().default(20),
});
titlesRouter.get('/', (req, res) => {
    const parsed = querySchema.safeParse(req.query);
    if (!parsed.success) {
        return res.status(400).json({ error: 'Invalid query params', details: parsed.error.flatten() });
    }
    const { q, genreId, minAvgRating, maxAvgRating, type, sort, page, pageSize } = parsed.data;
    const where = [];
    const params = {};
    if (q) {
        where.push('lower(t.title_name) LIKE :q');
        params.q = `%${q.toLowerCase()}%`;
    }
    if (type) {
        where.push('t.type = :type');
        params.type = type;
    }
    if (genreId) {
        where.push('EXISTS (SELECT 1 FROM title_genres tg WHERE tg.title_id = t.title_id AND tg.genre_id = :genreId)');
        params.genreId = genreId;
    }
    // HAVING for agg rating filters
    const having = [];
    if (minAvgRating !== undefined) {
        having.push('avg_rating >= :minAvgRating');
        params.minAvgRating = minAvgRating;
    }
    if (maxAvgRating !== undefined) {
        having.push('avg_rating <= :maxAvgRating');
        params.maxAvgRating = maxAvgRating;
    }
    const whereSql = where.length ? `WHERE ${where.join(' AND ')}` : '';
    const havingSql = having.length ? `HAVING ${having.join(' AND ')}` : '';
    const orderBy = (() => {
        switch (sort) {
            case 'oldest':
                return 't.created_at ASC';
            case 'rating_desc':
                return 'avg_rating DESC, rating_count DESC';
            case 'rating_asc':
                return 'avg_rating ASC, rating_count DESC';
            case 'name_asc':
                return 't.title_name ASC';
            case 'newest':
            default:
                return 't.created_at DESC';
        }
    })();
    const offset = (page - 1) * pageSize;
    params.limit = pageSize;
    params.offset = offset;
    const db = getDb();
    const sql = `
    SELECT
      t.title_id,
      t.type,
      t.title_name,
      t.release_year,
      t.runtime_minutes,
      t.seasons_count,
      t.poster_url,
      t.created_at,
      COALESCE(AVG(r.rating_value), NULL) AS avg_rating,
      COUNT(r.rating_id) AS rating_count
    FROM titles t
    LEFT JOIN ratings r ON r.title_id = t.title_id
    ${whereSql}
    GROUP BY t.title_id
    ${havingSql}
    ORDER BY ${orderBy}
    LIMIT :limit OFFSET :offset;
  `;
    const rows = db.prepare(sql).all(params);
    // Total count for pagination (count titles after filters + having)
    const countSql = `
    SELECT COUNT(*) AS total
    FROM (
      SELECT t.title_id,
             COALESCE(AVG(r.rating_value), NULL) AS avg_rating
      FROM titles t
      LEFT JOIN ratings r ON r.title_id = t.title_id
      ${whereSql}
      GROUP BY t.title_id
      ${havingSql}
    ) x;
  `;
    const total = db.prepare(countSql).get(params).total;
    return res.json({
        data: rows,
        meta: { page, pageSize, total, totalPages: Math.ceil(total / pageSize) },
    });
});
