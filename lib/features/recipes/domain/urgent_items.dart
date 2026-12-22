import '../../food/domain/food_item.dart';

/// Aliments à cuisiner en priorité : bientôt périmés, mais PAS périmés.
/// Sécurité alimentaire : on ne propose jamais de cuisiner un aliment périmé.
List<FoodItem> selectUrgentItems(
  List<FoodItem> items, {
  DateTime? now,
  int max = 6,
}) {
  final candidates = items.where((item) {
    final freshness = item.freshness(now);
    return freshness == Freshness.urgent || freshness == Freshness.soon;
  }).toList()
    ..sort((a, b) => a.effectiveExpiryDate.compareTo(b.effectiveExpiryDate));
  return candidates.take(max).toList();
}