double calculateRevenue({
  required double quantityKg,
  required double pricePerKg,
}) => quantityKg * pricePerKg;

double calculateProfit({required double revenue, required double costs}) =>
    revenue - costs;

double calculateBreakEvenPrice({
  required double costs,
  required double quantityKg,
}) => quantityKg <= 0 ? 0 : costs / quantityKg;

double calculateInventory({
  required double harvestedKg,
  required double soldKg,
}) => (harvestedKg - soldKg).clamp(0, double.infinity);

double calculateYieldPerHectare({
  required double quantityKg,
  required double areaHa,
}) => areaHa <= 0 ? 0 : quantityKg / areaHa;
