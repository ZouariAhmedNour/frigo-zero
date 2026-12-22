import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/domain/food_item.dart';
import 'package:frigo_zero/features/food/presentation/viewmodels/inventory_view_model.dart';

void main() {
  final now = DateTime(2026, 12, 20);

  FoodItem expiringIn(int days) => FoodItem(
        name: 'Aliment J$days',
        category: FoodCategory.other,
        purchaseDate: now,
        expiryDate: DateTime(now.year, now.month, now.day + days),
      );

  final items = [expiringIn(-1), expiringIn(1), expiringIn(4), expiringIn(10)];

  List<String> namesFor(InventoryFilter filter) => items
      .where((item) => filter.matches(item, now))
      .map((item) => item.name)
      .toList();

  test('Tous garde tout', () {
    expect(namesFor(InventoryFilter.all), hasLength(4));
  });
  test('chaque filtre garde le bon niveau de fraîcheur', () {
    expect(namesFor(InventoryFilter.expired), ['Aliment J-1']);
    expect(namesFor(InventoryFilter.urgent), ['Aliment J1']);
    expect(namesFor(InventoryFilter.soon), ['Aliment J4']);
    expect(namesFor(InventoryFilter.fresh), ['Aliment J10']);
  });
}