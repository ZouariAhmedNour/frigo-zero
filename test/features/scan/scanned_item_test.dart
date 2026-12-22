import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/domain/food_item.dart';
import 'package:frigo_zero/features/scan/domain/scanned_item.dart';

void main() {
  test('la date estimée = date d’achat + durée de conservation', () {
    const yogurt = ScannedItem(
      name: 'Yaourt nature',
      category: FoodCategory.dairy,
      shelfLifeDays: 14,
    );

    final food = yogurt.toFoodItem(DateTime(2026, 12, 19));

    expect(food.expiryDate, DateTime(2027, 1, 2));
    expect(food.expirySource, ExpirySource.estimated);
  });
}