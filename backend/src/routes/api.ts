import { Router } from 'express';
import { z } from 'zod';
import { commodities } from '../catalog/commodities.js';
import { env } from '../config/env.js';
import { PriceObservationModel } from '../models/price-observation.js';
import { refreshPricesIfStale } from '../services/price-sync.js';

export const apiRouter = Router();

apiRouter.get('/commodities', (req, res) => {
  const category = typeof req.query.category === 'string' ? req.query.category : undefined;
  const query = typeof req.query.q === 'string' ? req.query.q.trim().toLocaleLowerCase('vi') : '';
  const items = commodities.filter((commodity) =>
    (!category || commodity.category === category) &&
    (!query || commodity.name.toLocaleLowerCase('vi').includes(query)),
  );
  res.json({ items, count: items.length });
});

const latestQuery = z.object({
  commodityId: z.string().trim().min(1).optional(),
  provinceCode: z.string().trim().min(1).optional(),
}).strict();

apiRouter.get('/market/prices/latest', async (req, res, next) => {
  const parsed = latestQuery.safeParse(req.query);
  if (!parsed.success) {
    res.status(400).json({ code: 'INVALID_QUERY', message: 'Bộ lọc giá không hợp lệ.' });
    return;
  }
  if (!env.MONGODB_URI || !PriceObservationModel.db.readyState) {
    res.status(503).json({
      code: 'PRICE_SOURCE_UNAVAILABLE',
      message: 'Chưa cấu hình MongoDB Atlas và nguồn dữ liệu giá đã được xác minh.',
      items: [],
    });
    return;
  }
  try {
    await refreshPricesIfStale();
    const filter: Record<string, unknown> = {};
    if (parsed.data.commodityId) filter.commodityId = parsed.data.commodityId;
    if (parsed.data.provinceCode) filter.provinceCode = parsed.data.provinceCode;
    const observations = await PriceObservationModel.find(filter)
      .sort({ observedAt: -1 })
      .limit(200)
      .lean();
    const latestByMarket = new Map<string, (typeof observations)[number]>();
    for (const observation of observations) {
      const key = `${observation.commodityId}:${observation.market}`;
      if (!latestByMarket.has(key)) latestByMarket.set(key, observation);
    }
    res.setHeader('Cache-Control', `public, max-age=${env.CACHE_TTL_SECONDS}`);
    res.json({ items: [...latestByMarket.values()], count: latestByMarket.size });
  } catch (error) {
    next(error);
  }
});

const historyQuery = z.object({
  commodityId: z.string().trim().min(1),
  market: z.string().trim().min(1).optional(),
  from: z.coerce.date().optional(),
  to: z.coerce.date().optional(),
  limit: z.coerce.number().int().min(1).max(365).default(90),
}).strict();

apiRouter.get('/market/prices/history', async (req, res, next) => {
  const parsed = historyQuery.safeParse(req.query);
  if (!parsed.success) {
    res.status(400).json({ code: 'INVALID_QUERY', message: 'Khoảng thời gian hoặc bộ lọc không hợp lệ.' });
    return;
  }
  if (!env.MONGODB_URI || !PriceObservationModel.db.readyState) {
    res.status(503).json({
      code: 'PRICE_SOURCE_UNAVAILABLE',
      message: 'Chưa cấu hình MongoDB Atlas và nguồn dữ liệu giá đã được xác minh.',
      items: [],
    });
    return;
  }
  try {
    await refreshPricesIfStale();
    const filter: Record<string, unknown> = { commodityId: parsed.data.commodityId };
    if (parsed.data.market) filter.market = parsed.data.market;
    if (parsed.data.from || parsed.data.to) {
      const observedAt: Record<string, Date> = {};
      if (parsed.data.from) observedAt.$gte = parsed.data.from;
      if (parsed.data.to) observedAt.$lte = parsed.data.to;
      filter.observedAt = observedAt;
    }
    const items = await PriceObservationModel.find(filter)
      .sort({ observedAt: -1 })
      .limit(parsed.data.limit)
      .lean();
    res.setHeader('Cache-Control', `public, max-age=${env.CACHE_TTL_SECONDS}`);
    res.json({ items: items.reverse(), count: items.length });
  } catch (error) {
    next(error);
  }
});
