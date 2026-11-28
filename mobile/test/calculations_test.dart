import 'package:flutter_test/flutter_test.dart';
import 'package:nong_san_viet/core/calculations.dart';

void main() {
  group('season calculations', () {
    test('calculates revenue and profit in VND', () {
      final revenue = calculateRevenue(quantityKg: 2000, pricePerKg: 98500);
      expect(revenue, 197000000);
      expect(calculateProfit(revenue: revenue, costs: 30000000), 167000000);
    });

    test('calculates break-even price and handles zero quantity', () {
      expect(calculateBreakEvenPrice(costs: 30000000, quantityKg: 2000), 15000);
      expect(calculateBreakEvenPrice(costs: 30000000, quantityKg: 0), 0);
    });

    test('inventory is nonnegative and yield handles zero area', () {
      expect(calculateInventory(harvestedKg: 2000, soldKg: 1500), 500);
      expect(calculateInventory(harvestedKg: 500, soldKg: 700), 0);
      expect(
        calculateYieldPerHectare(quantityKg: 2000, areaHa: 1.5),
        closeTo(1333.33, .01),
      );
      expect(calculateYieldPerHectare(quantityKg: 2000, areaHa: 0), 0);
    });
  });
}
