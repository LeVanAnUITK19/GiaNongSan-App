export type ProviderPrice = {
  commodityId: string;
  price: number;
  currency: 'VND';
  unit: string;
  market: string;
  provinceCode?: string;
  source: string;
  sourceRecordId: string;
  observedAt: Date;
  fetchedAt: Date;
  quality?: 'unknown' | 'standard' | 'premium';
  notes?: string;
};

export interface PriceProvider {
  readonly name: string;
  isConfigured(): boolean;
  fetchLatest(): Promise<ProviderPrice[]>;
}
