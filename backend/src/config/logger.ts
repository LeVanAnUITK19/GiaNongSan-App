import pino from 'pino';
import { env } from './env.js';

export const logger = pino({
  level: env.LOG_LEVEL,
  redact: {
    paths: ['req.headers.authorization', 'req.headers.cookie', '*.MONGODB_URI', '*.API_KEY'],
    censor: '[REDACTED]',
  },
  base: { service: 'nong-san-viet-api' },
});
