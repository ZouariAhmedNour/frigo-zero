import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/fridge/domain/fridge_zone.dart';

void main() {
  test('chaque catégorie est rangée dans exactement une zone', () {
    for (final category in FoodCategory.values) {
      final zones = FridgeZone.values
          .where((zone) => zone.categories.contains(category));
      expect(zones, hasLength(1), reason: '$category');
    }
  });

  test('viande et poisson dans la zone la plus froide', () {
    expect(FridgeZone.of(FoodCategory.meat), FridgeZone.bottom);
    expect(FridgeZone.of(FoodCategory.fish), FridgeZone.bottom);
  });
}