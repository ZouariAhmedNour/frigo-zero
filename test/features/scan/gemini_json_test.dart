import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/scan/data/gemini_receipt_parser.dart';

void main() {
  final now = DateTime(2026, 12, 20);

  test('convertit une réponse valide', () {
    final result = receiptFromGeminiJson({
      'purchaseDate': '2026-12-17',
      'items': [
        {
          'name': 'Yaourt nature',
          'category': 'dairy',
          'quantity': 4,
          'isFood': true,
          'shelfLifeDays': 14,
        },
      ],
    }, now: now);

    expect(result.purchaseDate, DateTime(2026, 12, 17));
    expect(result.items.single.category, FoodCategory.dairy);
    expect(result.items.single.shelfLifeDays, 14);
  });

  test('borne les valeurs absurdes et ignore les articles sans nom', () {
    final result = receiptFromGeminiJson({
      'purchaseDate': '2031-01-01', // dans le futur : refusée
      'items': [
        {'name': '', 'category': 'dairy'},
        {
          'name': 'Fromage',
          'category': 'inconnue',
          'quantity': 5000,
          'shelfLifeDays': -3,
        },
      ],
    }, now: now);

    expect(result.purchaseDate, isNull);
    expect(result.items, hasLength(1));
    expect(result.items.single.category, FoodCategory.other);
    expect(result.items.single.quantity, 99);
    expect(result.items.single.shelfLifeDays, 1);
  });
}