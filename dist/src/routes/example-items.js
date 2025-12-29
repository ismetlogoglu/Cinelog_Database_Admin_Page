import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../db/prisma.js';
export const exampleItemsRouter = Router();
const CreateExampleItemBody = z.object({
    name: z.string().min(1).max(200),
});
exampleItemsRouter.get('/', async (_req, res, next) => {
    try {
        const items = await prisma.exampleItem.findMany({ orderBy: { id: 'desc' } });
        res.json(items);
    }
    catch (err) {
        next(err);
    }
});
exampleItemsRouter.post('/', async (req, res, next) => {
    try {
        const body = CreateExampleItemBody.parse(req.body);
        const created = await prisma.exampleItem.create({ data: body });
        res.status(201).json(created);
    }
    catch (err) {
        next(err);
    }
});
