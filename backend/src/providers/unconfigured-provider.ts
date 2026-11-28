import type { PriceProvider, ProviderPrice } from './provider.interface.js';

/**
 * Deliberately returns no observations. Replace this adapter only after a
 * provider's official API, commercial use, quota, and redistribution terms
 * have been checked and recorded in docs/DATA_PROVIDERS.md.
 */
export class UnconfiguredPriceProvider implements PriceProvider {
  constructor(readonly name: string) {}

  isConfigured(): boolean {
    return false;
  }

  async fetchLatest(): Promise<ProviderPrice[]> {
    return [];
  }
}
