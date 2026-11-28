import { env } from '../config/env.js';
import { logger } from '../config/logger.js';
import { PriceObservationModel } from '../models/price-observation.js';
import { Nongsan360PriceProvider } from '../providers/nongsan360-provider.js';

const provider = new Nongsan360PriceProvider();
let refreshInFlight: Promise<void> | undefined;

/** Refreshes the provider cache on the first price request, then at most once per configured interval. */
export async function refreshPricesIfStale(): Promise<void> {
  if (!provider.isConfigured()) return;
  if (refreshInFlight) return refreshInFlight;

  const refresh = (async () => {
    const latest = await PriceObservationModel.findOne({ source: provider.name })
      .sort({ fetchedAt: -1 })
      .select({ fetchedAt: 1 })
      .lean();
    const latestFetchedAt = latest?.fetchedAt?.getTime();
    const refreshIntervalMs = env.NONGSAN360_REFRESH_INTERVAL_MINUTES * 60_000;
    if (latestFetchedAt && Date.now() - latestFetchedAt < refreshIntervalMs) return;

    const observations = await provider.fetchLatest();
    const operations = observations.map((observation) => ({
      updateOne: {
        filter: { source: observation.source, sourceRecordId: observation.sourceRecordId },
        update: { $set: observation },
        upsert: true,
      },
    }));
    const result = await PriceObservationModel.bulkWrite(operations, { ordered: false });
    logger.info({
      provider: provider.name,
      received: observations.length,
      inserted: result.upsertedCount,
      updated: result.modifiedCount,
    }, 'Price observations synchronized.');
  })();

  refreshInFlight = refresh;
  try {
    await refresh;
  } finally {
    if (refreshInFlight === refresh) refreshInFlight = undefined;
  }
}
