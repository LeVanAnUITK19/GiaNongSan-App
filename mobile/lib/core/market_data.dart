import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_store.dart';

enum MarketDataSource { live, cached, demo, empty, unavailable }

const _marketLabels = <String, String>{
  'toàn quốc': 'Toàn quốc',
  'dak-lak': 'Đắk Lắk',
  'dak-nong': 'Đắk Nông',
  'gia-lai': 'Gia Lai',
  'kon-tum': 'Kon Tum',
  'lam-dong': 'Lâm Đồng',
  'dong-nai': 'Đồng Nai',
  'ben-tre': 'Bến Tre',
  'tien-giang': 'Tiền Giang',
  'binh-phuoc': 'Bình Phước',
  'binh-duong': 'Bình Dương',
  'binh-thuan': 'Bình Thuận',
  'tay-ninh': 'Tây Ninh',
  'vinh-long': 'Vĩnh Long',
  'soc-trang': 'Sóc Trăng',
  'an-giang': 'An Giang',
  'can-tho': 'Cần Thơ',
  'dong-thap': 'Đồng Tháp',
};

String formatMarketLabel(String market) {
  final key = market.trim().toLowerCase().replaceAll('_', '-');
  final localized = _marketLabels[key];
  if (localized != null) return localized;
  return market
      .split(RegExp(r'[-_]'))
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}

class LatestQuotesResult {
  const LatestQuotesResult({
    required this.quotes,
    required this.source,
    this.requestFailed = false,
  });

  final List<CommodityQuote> quotes;
  final MarketDataSource source;
  final bool requestFailed;
}

class CommodityQuote {
  const CommodityQuote({
    required this.id,
    required this.name,
    required this.group,
    required this.price,
    required this.change,
    required this.unit,
    required this.icon,
    this.market = 'Toàn quốc',
    this.source = '',
    this.observedAt,
    this.isDemo = false,
    this.isCached = false,
    this.positive = true,
    this.hasChange = true,
  });

  final String id;
  final String name;
  final String group;
  final int price;
  final int change;
  final String unit;
  final IconData icon;
  final String market;
  final String source;
  final DateTime? observedAt;
  final bool isDemo;
  final bool isCached;
  final bool positive;
  final bool hasChange;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'group': group,
    'price': price,
    'change': change,
    'unit': unit,
    'market': market,
    'source': source,
    'observedAt': observedAt?.toIso8601String(),
    'positive': positive,
    'isDemo': isDemo,
    'isCached': isCached,
    'hasChange': hasChange,
  };

  static CommodityQuote? fromApi(Map<String, dynamic> json) {
    final id = json['commodityId']?.toString();
    final descriptor = _catalog[id];
    final rawPrice = json['price'];
    final price = rawPrice is num
        ? rawPrice.round()
        : int.tryParse('$rawPrice');
    final observed = DateTime.tryParse('${json['observedAt'] ?? ''}');
    if (descriptor == null || price == null || price < 0 || observed == null) {
      return null;
    }
    final changeValue = json['change'];
    final change = changeValue is num ? changeValue.round() : 0;
    return CommodityQuote(
      id: id!,
      name: descriptor.$1,
      group: descriptor.$2,
      price: price,
      change: change,
      unit: json['unit']?.toString() ?? 'kg',
      icon: descriptor.$3,
      market: json['market']?.toString() ?? 'Không rõ khu vực',
      source: json['source']?.toString() ?? '',
      observedAt: observed,
      positive: change >= 0,
      hasChange: changeValue is num,
    );
  }

  static CommodityQuote? fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    final descriptor = _catalog[id];
    final rawPrice = json['price'];
    final price = rawPrice is num
        ? rawPrice.round()
        : int.tryParse('$rawPrice');
    if (id == null || descriptor == null || price == null || price < 0) {
      return null;
    }
    final observed = DateTime.tryParse('${json['observedAt'] ?? ''}');
    final rawChange = json['change'];
    final change = rawChange is num ? rawChange.round() : 0;
    return CommodityQuote(
      id: id,
      name: descriptor.$1,
      group: descriptor.$2,
      price: price,
      change: change,
      unit: json['unit']?.toString() ?? 'kg',
      icon: descriptor.$3,
      market: json['market']?.toString() ?? 'Toàn quốc',
      source: json['source']?.toString() ?? '',
      observedAt: observed,
      isDemo: json['isDemo'] == true,
      isCached: json['isCached'] == true,
      positive: json['positive'] is bool
          ? json['positive'] as bool
          : change >= 0,
      hasChange: json['hasChange'] is bool
          ? json['hasChange'] as bool
          : json['isDemo'] == true,
    );
  }

  CommodityQuote cached() => CommodityQuote(
    id: id,
    name: name,
    group: group,
    price: price,
    change: change,
    unit: unit,
    icon: icon,
    market: market,
    source: source,
    observedAt: observedAt,
    isDemo: false,
    isCached: true,
    positive: positive,
    hasChange: hasChange,
  );

  CommodityQuote copyWith({String? market}) => CommodityQuote(
    id: id,
    name: name,
    group: group,
    price: price,
    change: change,
    unit: unit,
    icon: icon,
    market: market ?? this.market,
    source: source,
    observedAt: observedAt,
    isDemo: isDemo,
    isCached: isCached,
    positive: positive,
    hasChange: hasChange,
  );
}

class SavedMarketPreferences {
  static const _favoritesKey = 'favorite_quotes_v1';
  static const _alertsKey = 'price_alerts_v1';

  static Future<List<CommodityQuote>> favorites() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getStringList(_favoritesKey) ?? const [];
    return encoded
        .map((item) {
          try {
            final decoded = jsonDecode(item);
            return decoded is Map
                ? CommodityQuote.fromJson(Map<String, dynamic>.from(decoded))
                : null;
          } catch (_) {
            return null;
          }
        })
        .whereType<CommodityQuote>()
        .toList();
  }

  static Future<bool> toggleFavorite(CommodityQuote quote) async {
    final saved = await favorites();
    final exists = saved.any(
      (item) => item.id == quote.id && item.market == quote.market,
    );
    final updated = exists
        ? saved.where(
            (item) => item.id != quote.id || item.market != quote.market,
          )
        : [...saved, quote];
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      _favoritesKey,
      updated.map((item) => jsonEncode(item.toJson())).toList(),
    );
    return !exists;
  }

  static Future<void> removeFavorite(CommodityQuote quote) async {
    final saved = await favorites();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      _favoritesKey,
      saved
          .where((item) => item.id != quote.id || item.market != quote.market)
          .map((item) => jsonEncode(item.toJson()))
          .toList(),
    );
  }

  static Future<List<Map<String, dynamic>>> priceAlerts() async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(_alertsKey) ?? const [])
        .map((item) {
          try {
            final decoded = jsonDecode(item);
            return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
          } catch (_) {
            return null;
          }
        })
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  static Future<void> savePriceAlert(
    CommodityQuote quote,
    int threshold,
  ) async {
    if (threshold <= 0) throw ArgumentError.value(threshold, 'threshold');
    final alerts = await priceAlerts();
    alerts.removeWhere(
      (item) =>
          item['commodityId'] == quote.id && item['market'] == quote.market,
    );
    alerts.add({
      'commodityId': quote.id,
      'name': quote.name,
      'market': quote.market,
      'unit': quote.unit,
      'threshold': threshold,
      'direction': 'above',
    });
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      _alertsKey,
      alerts.map(jsonEncode).toList(),
    );
  }

  static Future<void> removePriceAlert(Map<String, dynamic> alert) async {
    final alerts = await priceAlerts();
    alerts.removeWhere(
      (item) =>
          item['commodityId'] == alert['commodityId'] &&
          item['market'] == alert['market'],
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      _alertsKey,
      alerts.map(jsonEncode).toList(),
    );
  }
}

const _catalog = <String, (String, String, IconData)>{
  'coffee-robusta': ('Cà phê Robusta', 'Cà phê', Icons.coffee_rounded),
  'coffee-arabica': ('Cà phê Arabica', 'Cà phê', Icons.coffee_rounded),
  'black-pepper': ('Hồ tiêu đen', 'Hồ tiêu', Icons.grain_rounded),
  'white-pepper': ('Hồ tiêu trắng', 'Hồ tiêu', Icons.grain_rounded),
  'live-hog': ('Heo hơi', 'Chăn nuôi', Icons.pets_rounded),
  'paddy-rice': ('Lúa', 'Lúa gạo', Icons.rice_bowl_rounded),
  'milled-rice': ('Gạo', 'Lúa gạo', Icons.rice_bowl_rounded),
  'durian': ('Sầu riêng', 'Trái cây', Icons.spa_rounded),
  'rubber': ('Cao su', 'Nguyên liệu', Icons.park_rounded),
  'cashew': ('Hạt điều', 'Hạt', Icons.circle_outlined),
  'cacao': ('Ca cao', 'Hạt', Icons.circle_outlined),
  'dragon-fruit': ('Thanh long', 'Trái cây', Icons.spa_rounded),
  'mango': ('Xoài', 'Trái cây', Icons.spa_rounded),
};

const demoQuotes = <CommodityQuote>[
  CommodityQuote(
    id: 'coffee-robusta',
    name: 'Cà phê Robusta',
    group: 'Cà phê',
    price: 98500,
    change: 1500,
    unit: 'kg',
    icon: Icons.coffee_rounded,
    market: 'Đắk Lắk',
    isDemo: true,
  ),
  CommodityQuote(
    id: 'coffee-arabica',
    name: 'Cà phê Arabica',
    group: 'Cà phê',
    price: 118000,
    change: 2000,
    unit: 'kg',
    icon: Icons.coffee_rounded,
    market: 'Lâm Đồng',
    isDemo: true,
  ),
  CommodityQuote(
    id: 'black-pepper',
    name: 'Hồ tiêu đen',
    group: 'Hồ tiêu',
    price: 145000,
    change: 2000,
    unit: 'kg',
    icon: Icons.grain_rounded,
    market: 'Gia Lai',
    isDemo: true,
  ),
  CommodityQuote(
    id: 'live-hog',
    name: 'Heo hơi',
    group: 'Chăn nuôi',
    price: 65000,
    change: 1000,
    unit: 'kg',
    icon: Icons.pets_rounded,
    market: 'Toàn quốc',
    isDemo: true,
    positive: false,
  ),
  CommodityQuote(
    id: 'paddy-rice',
    name: 'Lúa gạo',
    group: 'Lúa gạo',
    price: 7200,
    change: 0,
    unit: 'kg',
    icon: Icons.rice_bowl_rounded,
    market: 'Đồng bằng sông Cửu Long',
    isDemo: true,
    positive: false,
  ),
  CommodityQuote(
    id: 'durian',
    name: 'Sầu riêng',
    group: 'Trái cây',
    price: 75000,
    change: 3000,
    unit: 'kg',
    icon: Icons.spa_rounded,
    market: 'Đắk Lắk',
    isDemo: true,
  ),
  CommodityQuote(
    id: 'cashew',
    name: 'Hạt điều',
    group: 'Hạt',
    price: 62000,
    change: 500,
    unit: 'kg',
    icon: Icons.circle_outlined,
    market: 'Đồng Nai',
    isDemo: true,
  ),
  CommodityQuote(
    id: 'rubber',
    name: 'Cao su',
    group: 'Nguyên liệu',
    price: 38500,
    change: 250,
    unit: 'kg',
    icon: Icons.park_rounded,
    market: 'Tây Nguyên',
    isDemo: true,
  ),
];

class PricePoint {
  const PricePoint(this.date, this.price);
  final DateTime date;
  final double price;
}

class MarketDataRepository {
  MarketDataRepository({Dio? client})
    : _dio =
          client ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 25),
            ),
          );
  final Dio _dio;

  static const _baseUrlValue = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://gianongsan-app.onrender.com/api/v1',
  );
  static final _baseUrl = _baseUrlValue.replaceFirst(RegExp(r'/+$'), '');
  static const _cacheKey = 'latest_price_cache_v1';

  Future<List<CommodityQuote>> latest({String? market}) async =>
      (await loadLatest(market: market)).quotes;

  Future<LatestQuotesResult> loadLatest({String? market}) async {
    if (_baseUrl.isEmpty) {
      if (enableDemoData) {
        return LatestQuotesResult(
          quotes: _filterMarket(demoQuotes, market),
          source: MarketDataSource.demo,
        );
      }
      final cached = await _cachedOrEmpty();
      return LatestQuotesResult(
        quotes: _filterMarket(cached, market),
        source: cached.isEmpty
            ? MarketDataSource.empty
            : MarketDataSource.cached,
      );
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '$_baseUrl/market/prices/latest',
      );
      final rows = response.data?['items'];
      if (rows is! List) {
        throw const FormatException('API không trả danh sách giá.');
      }
      final items = rows
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row))
          .map(CommodityQuote.fromApi)
          .whereType<CommodityQuote>()
          .toList();
      if (rows.isNotEmpty && items.isEmpty) {
        throw const FormatException('Không đọc được mã hoặc giá từ API.');
      }
      if (items.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          _cacheKey,
          jsonEncode(items.map((item) => item.toJson()).toList()),
        );
        return LatestQuotesResult(
          quotes: _filterMarket(items, market),
          source: MarketDataSource.live,
        );
      }
      final cached = await _cachedOrEmpty();
      return LatestQuotesResult(
        quotes: _filterMarket(cached, market),
        source: cached.isEmpty
            ? MarketDataSource.empty
            : MarketDataSource.cached,
      );
    } catch (_) {
      // Preserve the last known real quote, marked as cached, when API access fails.
    }
    if (enableDemoData) {
      return LatestQuotesResult(
        quotes: _filterMarket(demoQuotes, market),
        source: MarketDataSource.demo,
        requestFailed: true,
      );
    }
    final cached = await _cachedOrEmpty();
    return LatestQuotesResult(
      quotes: _filterMarket(cached, market),
      source: cached.isEmpty
          ? MarketDataSource.unavailable
          : MarketDataSource.cached,
      requestFailed: true,
    );
  }

  Future<List<PricePoint>> history({
    required String commodityId,
    String? market,
    int days = 30,
  }) async {
    if (_baseUrl.isEmpty) return const [];
    final to = DateTime.now().toUtc();
    final from = to.subtract(Duration(days: days.clamp(1, 365).toInt()));
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '$_baseUrl/market/prices/history',
        queryParameters: {
          'commodityId': commodityId,
          'market': ?market,
          'from': from.toIso8601String(),
          'to': to.toIso8601String(),
          'limit': 365,
        },
      );
      final rows = response.data?['items'];
      if (rows is! List) return const [];
      final points = <PricePoint>[];
      for (final row in rows.whereType<Map<String, dynamic>>()) {
        final date = DateTime.tryParse('${row['observedAt'] ?? ''}');
        final price = row['price'];
        if (date != null && price is num && price >= 0) {
          points.add(PricePoint(date, price.toDouble()));
        }
      }
      return points;
    } catch (_) {
      return const [];
    }
  }

  Future<List<CommodityQuote>> _cachedOrEmpty() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_cacheKey);
    if (encoded == null) return const [];
    try {
      final rows = jsonDecode(encoded);
      if (rows is! List) return const [];
      return rows
          .whereType<Map<String, dynamic>>()
          .map((row) {
            final descriptor = _catalog[row['id']];
            final observed = DateTime.tryParse('${row['observedAt'] ?? ''}');
            if (descriptor == null ||
                row['price'] is! num ||
                observed == null) {
              return null;
            }
            return CommodityQuote(
              id: row['id'] as String,
              name: descriptor.$1,
              group: descriptor.$2,
              price: (row['price'] as num).round(),
              change: row['change'] is num ? (row['change'] as num).round() : 0,
              unit: row['unit'] as String? ?? 'kg',
              icon: descriptor.$3,
              market: row['market'] as String? ?? 'Không rõ khu vực',
              source: row['source'] as String? ?? '',
              observedAt: observed,
              isCached: true,
              positive: row['positive'] as bool? ?? true,
              hasChange: row['hasChange'] as bool? ?? false,
            );
          })
          .whereType<CommodityQuote>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  List<CommodityQuote> _filterMarket(
    List<CommodityQuote> values,
    String? market,
  ) {
    if (market == null || market == 'Toàn quốc') return values;
    final filtered = values
        .where((quote) => quote.market == market || quote.market == 'Toàn quốc')
        .toList();
    return filtered;
  }
}
