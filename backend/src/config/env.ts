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
  NONGSAN360_ENABLED: z.coerce.boolean().optional(),
  NONGSAN360_BASE_URL: z.string().trim().default('https://nongsan360.com/api/v1'),
  NONGSAN360_API_KEY: z.string().default(''),
  NONGSAN360_PRICE_TYPE: z.enum(['tai_vuon', 'thu_mua', 'dai_ly', 'xuat_khau', 'quoc_te']).default('thu_mua'),
  NONGSAN360_REFRESH_INTERVAL_MINUTES: z.coerce.number().int().min(30).max(1440).default(360),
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

export const env = {
  ...parsed.data,
  // Setting the provider key is enough to enable it unless explicitly disabled.
  NONGSAN360_ENABLED: parsed.data.NONGSAN360_ENABLED ?? Boolean(parsed.data.NONGSAN360_API_KEY.trim()),
};
export const allowedOrigins = env.CORS_ALLOWED_ORIGINS.split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);
