import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nong_san_viet/core/market_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('favorite quotes persist locally and toggle off', () async {
    SharedPreferences.setMockInitialValues({});
    const quote = CommodityQuote(
      id: 'coffee-robusta',
      name: 'Cà phê Robusta',
      group: 'Cà phê',
      price: 98500,
      change: 1500,
      unit: 'kg',
      icon: Icons.coffee_rounded,
      market: 'Đắk Lắk',
      source: 'Test',
      isDemo: true,
      positive: true,
    );

    expect(await SavedMarketPreferences.toggleFavorite(quote), isTrue);
    final saved = (await SavedMarketPreferences.favorites()).single;
    expect(saved.market, 'Đắk Lắk');
    expect(saved.isDemo, isTrue);
    expect(await SavedMarketPreferences.toggleFavorite(quote), isFalse);
    expect(await SavedMarketPreferences.favorites(), isEmpty);
  });

  test('saved quote decoder rejects unknown commodities', () {
    expect(CommodityQuote.fromJson({'id': 'unknown', 'price': 100}), isNull);
  });

  test(
    'price alert thresholds persist and replace by commodity and market',
    () async {
      SharedPreferences.setMockInitialValues({});
      const quote = CommodityQuote(
        id: 'coffee-robusta',
        name: 'Cà phê Robusta',
        group: 'Cà phê',
        price: 98500,
        change: 1500,
        unit: 'kg',
        icon: Icons.coffee_rounded,
        market: 'Đắk Lắk',
      );

      await SavedMarketPreferences.savePriceAlert(quote, 100000);
      await SavedMarketPreferences.savePriceAlert(quote, 110000);
      final alerts = await SavedMarketPreferences.priceAlerts();
      expect(alerts, hasLength(1));
      expect(alerts.single['threshold'], 110000);
    },
  );
}
