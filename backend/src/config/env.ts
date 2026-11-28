import dotenv from 'dotenv';
import { z } from 'zod';

dotenv.config();

const schema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().min(1).max(65535).default(3000),
  LOG_LEVEL: z.enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent']).default('info'),
  MONGODB_URI: z.string().trim().default(''),
  MONGODB_DB_NAME: z.string().default('nong_san_viet'),
  CORS_ALLOWED_ORIGINS: z.string().default(''),
  ENABLE_DEMO_DATA: z.coerce.boolean().default(false),
  CACHE_TTL_SECONDS: z.coerce.number().int().min(10).max(86400).default(600),
  DEFAULT_PRICE_STALE_AFTER_HOURS: z.coerce.number().int().min(1).max(720).default(36),
  NONGSAN360_ENABLED: z.coerce.boolean().default(false),
  NONGSAN360_BASE_URL: z.string().default(''),
  NONGSAN360_API_KEY: z.string().default(''),
  DULIEU_ENABLED: z.coerce.boolean().default(false),
  DULIEU_BASE_URL: z.string().default(''),
  DULIEU_API_KEY: z.string().default(''),
  DLPL_ENABLED: z.coerce.boolean().default(false),
  DLPL_BASE_URL: z.string().default(''),
  DLPL_API_KEY: z.string().default(''),
});

const parsed = schema.safeParse(process.env);
if (!parsed.success) {
  const errors = parsed.error.issues.map((issue) => `${issue.path.join('.')}: ${issue.message}`);
  throw new Error(`Cấu hình backend không hợp lệ:\n${errors.join('\n')}`);
}

export const env = parsed.data;
export const allowedOrigins = env.CORS_ALLOWED_ORIGINS.split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);
