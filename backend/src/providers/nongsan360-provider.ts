import { commodities } from '../catalog/commodities.js';
import { env } from '../config/env.js';
import type { PriceProvider, ProviderPrice } from './provider.interface.js';

type JsonRecord = Record<string, unknown>;

const sourceName = 'Nông Sản 360';
const defaultBaseUrl = 'https://nongsan360.com/api/v1';
const supportedCommodityIds = new Set(commodities.map((commodity) => commodity.id));

function asRecord(value: unknown): JsonRecord | undefined {
  return value !== null && typeof value === 'object' && !Array.isArray(value)
    ? value as JsonRecord
    : undefined;
}

function textValue(value: unknown): string | undefined {
  if (typeof value === 'string' || typeof value === 'number') {
    const text = String(value).trim();
    return text.length > 0 ? text : undefined;
  }
  const record = asRecord(value);
  if (!record) return undefined;
  return textValue(record.slug) ?? textValue(record.name) ?? textValue(record.title) ??
    textValue(record.code) ?? textValue(record.id);
}

function firstValue(record: JsonRecord, keys: string[]): unknown {
  for (const key of keys) {
    const value = record[key];
    if (value !== undefined && value !== null && value !== '') return value;
  }
  return undefined;
}

function firstText(record: JsonRecord, keys: string[]): string | undefined {
  return textValue(firstValue(record, keys));
}

function normalize(value: string): string {
  return value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')
    .replace(/Đ/g, 'D')
    .toLocaleLowerCase('vi')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');
}

function productValues(record: JsonRecord): string[] {
  const rawProduct = firstValue(record, ['product', 'commodity', 'item']);
  const productRecord = asRecord(rawProduct);
  return [
    firstText(record, ['product_slug', 'productSlug', 'commodity_slug', 'commoditySlug']),
    textValue(productRecord?.slug),
    textValue(productRecord?.name),
    firstText(record, ['product_name', 'productName', 'commodity_name', 'commodityName']),
    textValue(rawProduct),
    firstText(record, ['name', 'title']),
  ].filter((value): value is string => Boolean(value));
}

function mapCommodityId(values: string[]): string | undefined {
  for (const value of values) {
    const slug = normalize(value);
    if (supportedCommodityIds.has(slug)) return slug;
    if (slug.includes('arabica')) return 'coffee-arabica';
    if (slug.includes('robusta')) return 'coffee-robusta';
    if (slug.includes('ca-phe')) return 'coffee-robusta';
    if (slug.includes('ho-tieu-trang') || slug.includes('tieu-trang')) return 'white-pepper';
    if (slug.includes('ho-tieu') || slug.includes('tieu-den')) return 'black-pepper';
    if (slug.includes('heo-hoi') || slug.includes('lon-hoi')) return 'live-hog';
    if (slug === 'lua' || slug.includes('lua-gao') || slug.includes('paddy')) return 'paddy-rice';
    if (slug === 'gao' || slug.includes('gao-xuat') || slug.includes('milled-rice')) return 'milled-rice';
    if (slug.includes('sau-rieng') || slug.includes('durian')) return 'durian';
    if (slug.includes('cao-su') || slug.includes('rubber')) return 'rubber';
    if (slug.includes('hat-dieu') || slug.includes('cashew')) return 'cashew';
    if (slug.includes('ca-cao') || slug.includes('cacao')) return 'cacao';
    if (slug.includes('thanh-long') || slug.includes('dragon-fruit')) return 'dragon-fruit';
    if (slug.includes('xoai') || slug.includes('mango')) return 'mango';
  }
  return undefined;
}

function parsePrice(value: unknown): number | undefined {
  if (typeof value === 'number' && Number.isFinite(value) && value > 0) return value;
  if (typeof value !== 'string') return undefined;
  const numeric = value.trim().replace(/[^\d.,-]/g, '');
  if (!numeric || !/^-?\d+(?:[.,]\d+)*$/.test(numeric)) return undefined;
  if (/^\d{1,3}(?:[.,]\d{3})+$/.test(numeric)) {
    const grouped = Number(numeric.replace(/[.,]/g, ''));
    return Number.isFinite(grouped) && grouped > 0 ? grouped : undefined;
  }
  const parsed = Number(numeric.replace(',', '.'));
  return Number.isFinite(parsed) && parsed > 0 ? parsed : undefined;
}

function parseDate(value: unknown): Date | undefined {
  if (value instanceof Date && Number.isFinite(value.getTime())) return value;
  if (typeof value !== 'string' && typeof value !== 'number') return undefined;
  const parsed = new Date(value);
  return Number.isFinite(parsed.getTime()) ? parsed : undefined;
}

function responseRows(payload: unknown): JsonRecord[] {
  if (Array.isArray(payload)) return payload.filter((row): row is JsonRecord => Boolean(asRecord(row)));
  const root = asRecord(payload);
  const containers = [root?.data, root?.items, root?.prices, root?.results];
  for (const container of containers) {
    if (Array.isArray(container)) {
      return container.filter((row): row is JsonRecord => Boolean(asRecord(row)));
    }
    const nested = asRecord(container);
    if (!nested) continue;
    for (const key of ['items', 'prices', 'results', 'data']) {
      const rows = nested[key];
      if (Array.isArray(rows)) {
        return rows.filter((row): row is JsonRecord => Boolean(asRecord(row)));
      }
    }
  }
  const keys = root ? Object.keys(root).join(', ') : typeof payload;
  throw new Error(`Nông Sản 360 trả JSON không có danh sách giá (các trường gốc: ${keys}).`);
}

function toObservation(record: JsonRecord, fetchedAt: Date): ProviderPrice | undefined {
  const commodityId = mapCommodityId(productValues(record));
  const price = parsePrice(firstValue(record, [
    'price', 'price_vnd', 'priceValue', 'current_price', 'average_price', 'avg_price', 'value',
  ]));
  if (!commodityId || price === undefined) return undefined;

  const unitValue = firstText(record, ['unit', 'price_unit', 'priceUnit']);
  if (unitValue && !normalize(unitValue).includes('kg')) return undefined;

  const market = firstText(record, [
    'market', 'market_name', 'marketName', 'province_name', 'provinceName', 'province',
    'region_name', 'regionName', 'region', 'location',
  ]) ?? 'Toàn quốc';
  const sourceObservedAt = parseDate(firstValue(record, [
    'observedAt', 'observed_at', 'quotedAt', 'quoted_at', 'price_date', 'priceDate',
    'recordedAt', 'recorded_at', 'date', 'updatedAt', 'updated_at',
  ]));
  const observedAt = sourceObservedAt ?? fetchedAt;
  const sourceId = firstText(record, ['sourceRecordId', 'source_record_id', 'recordId', 'record_id', 'id']);
  const sourceRecordId = sourceId
    ? `${sourceId}:${normalize(market)}`
    : `${commodityId}:${normalize(market)}:${env.NONGSAN360_PRICE_TYPE}:${observedAt.toISOString()}`;
  const originalSource = firstText(record, ['source_name', 'sourceName', 'source']);
  const rawNotes = firstText(record, ['notes', 'note', 'description']);
  const notes = [
    `Loại giá: ${env.NONGSAN360_PRICE_TYPE}`,
    originalSource && normalize(originalSource) !== normalize(sourceName) ? `Nguồn gốc: ${originalSource}` : undefined,
    !sourceObservedAt ? 'Nguồn không trả thời điểm báo giá; thời điểm ghi nhận là lúc đồng bộ.' : undefined,
    rawNotes,
  ].filter((part): part is string => Boolean(part)).join(' · ');
  const rawQuality = normalize(firstText(record, ['quality', 'confidence']) ?? '');
  const quality = rawQuality === 'standard' || rawQuality === 'premium' ? rawQuality : 'unknown';

  return {
    commodityId,
    price,
    currency: 'VND',
    unit: 'kg',
    market,
    source: sourceName,
    sourceRecordId: sourceRecordId.slice(0, 240),
    observedAt,
    fetchedAt,
    quality,
    notes,
  };
}

export class Nongsan360PriceProvider implements PriceProvider {
  readonly name = sourceName;

  isConfigured(): boolean {
    return env.NONGSAN360_ENABLED && env.NONGSAN360_API_KEY.trim().length > 0;
  }

  async fetchLatest(): Promise<ProviderPrice[]> {
    if (!this.isConfigured()) {
      throw new Error('Nông Sản 360 chưa được cấu hình; cần bật nguồn và đặt NONGSAN360_API_KEY.');
    }

    const baseUrl = (env.NONGSAN360_BASE_URL || defaultBaseUrl).replace(/\/+$/, '');
    const url = new URL(`${baseUrl}/prices`);
    url.searchParams.set('type', env.NONGSAN360_PRICE_TYPE);
    const response = await fetch(url, {
      headers: {
        Accept: 'application/json',
        Authorization: `Bearer ${env.NONGSAN360_API_KEY}`,
      },
      signal: AbortSignal.timeout(15_000),
    });
    if (!response.ok) {
      throw new Error(`Nông Sản 360 API trả HTTP ${response.status}. Kiểm tra API key, hạn mức và quyền truy cập.`);
    }

    let payload: unknown;
    try {
      payload = await response.json();
    } catch {
      throw new Error('Nông Sản 360 API không trả JSON hợp lệ.');
    }

    const fetchedAt = new Date();
    const rows = responseRows(payload);
    const observations = rows
      .map((row) => toObservation(row, fetchedAt))
      .filter((observation): observation is ProviderPrice => observation !== undefined);
    if (observations.length === 0) {
      const sampleKeys = rows[0] ? Object.keys(rows[0]).join(', ') : 'không có bản ghi';
      throw new Error(`Nông Sản 360 trả ${rows.length} dòng nhưng không ánh xạ được giá kg trong danh mục app (trường mẫu: ${sampleKeys}).`);
    }
    return observations;
  }
}
