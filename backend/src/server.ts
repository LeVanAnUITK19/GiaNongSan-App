import mongoose from 'mongoose';
import { app } from './app.js';
import { env } from './config/env.js';
import { logger } from './config/logger.js';

let server: ReturnType<typeof app.listen> | undefined;

async function start(): Promise<void> {
  if (env.MONGODB_URI) {
    await mongoose.connect(env.MONGODB_URI, {
      dbName: env.MONGODB_DB_NAME,
      serverSelectionTimeoutMS: 8_000,
      maxPoolSize: 10,
    });
    logger.info('Connected to MongoDB Atlas.');
  } else {
    logger.warn('MONGODB_URI is empty; price persistence routes will report unavailable.');
  }

  server = app.listen(env.PORT, '0.0.0.0', () => {
    logger.info({ port: env.PORT }, 'Nông Sản Việt API is listening.');
  });
}

async function shutdown(signal: string): Promise<void> {
  logger.info({ signal }, 'Shutting down.');
  server?.close();
  await mongoose.disconnect();
  process.exit(0);
}

process.on('SIGINT', () => void shutdown('SIGINT'));
process.on('SIGTERM', () => void shutdown('SIGTERM'));

start().catch((error: unknown) => {
  logger.error({ err: error }, 'Unable to start API.');
  process.exitCode = 1;
});
