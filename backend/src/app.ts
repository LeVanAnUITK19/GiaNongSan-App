import cors from 'cors';
import express, { type ErrorRequestHandler } from 'express';
import helmet from 'helmet';
import { rateLimit } from 'express-rate-limit';
import pinoHttp from 'pino-http';
import mongoose from 'mongoose';
import { env, allowedOrigins } from './config/env.js';
import { logger } from './config/logger.js';
import { apiRouter } from './routes/api.js';

export const app = express();

app.disable('x-powered-by');
app.set('trust proxy', 1);
app.use(helmet());
app.use(cors({
  origin(origin, callback) {
    if (
      !origin ||
      (env.NODE_ENV === 'development' && allowedOrigins.length === 0) ||
      allowedOrigins.includes(origin)
    ) {
      callback(null, true);
      return;
    }
    callback(new Error('Origin is not allowed by CORS.'));
  },
  credentials: false,
}));
app.use(express.json({ limit: '256kb', strict: true }));
app.use(pinoHttp({ logger, redact: ['req.headers.authorization', 'req.headers.cookie'] }));
app.use(rateLimit({ windowMs: 60_000, limit: 120, standardHeaders: 'draft-8', legacyHeaders: false }));

app.get('/health', (_req, res) => {
  res.json({ status: 'ok', service: 'nong-san-viet-api', database: mongoose.connection.readyState ? 'connected' : 'not_configured' });
});

app.get('/ready', (_req, res) => {
  if (mongoose.connection.readyState !== 1) {
    res.status(503).json({ status: 'not_ready', reason: 'mongodb_not_connected' });
    return;
  }
  res.json({ status: 'ready' });
});

app.use('/api/v1', apiRouter);
app.use((_req, res) => res.status(404).json({ code: 'NOT_FOUND', message: 'Không tìm thấy đường dẫn.' }));

const errorHandler: ErrorRequestHandler = (error, _req, res, _next) => {
  logger.error({ err: error }, 'Request failed');
  if (res.headersSent) return;
  res.status(500).json({ code: 'INTERNAL_ERROR', message: 'Đã xảy ra lỗi. Vui lòng thử lại sau.' });
};
app.use(errorHandler);
