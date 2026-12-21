import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/domain/food_item.dart';

void main() {
  final today = DateTime(2026, 12, 19, 18, 30);

  FoodItem yogurtExpiringOn(DateTime expiry) => FoodItem(
        name: 'Yaourt nature',
        category: FoodCategory.dairy,
        purchaseDate: DateTime(2026, 12, 19),
        expiryDate: expiry,
      );

  group('daysLeft', () {
    test('compte les jours calendaires, pas les heures', () {
      expect(yogurtExpiringOn(DateTime(2026, 12, 31)).daysLeft(today), 12);
    });

    test('est négatif quand l’aliment est périmé', () {
      expect(yogurtExpiringOn(DateTime(2026, 12, 17)).daysLeft(today), -2);
    });
  });

  group('freshness', () {
    test('frais au-delà de 5 jours', () {
      expect(
        yogurtExpiringOn(DateTime(2026, 12, 31)).freshness(today),
        Freshness.fresh,
      );
    });
    test('bientôt entre 3 et 5 jours', () {
      expect(
        yogurtExpiringOn(DateTime(2026, 12, 23)).freshness(today),
        Freshness.soon,
      );
    });
    test('urgent à 2 jours ou moins', () {
      expect(
        yogurtExpiringOn(DateTime(2026, 12, 21)).freshness(today),
        Freshness.urgent,
      );
    });
    test('périmé avant aujourd’hui', () {
      expect(
        yogurtExpiringOn(DateTime(2026, 12, 18)).freshness(today),
        Freshness.expired,
      );
    });
  });

  group('copyWith', () {
    test('modifie seulement les champs donnés', () {
      final item = yogurtExpiringOn(DateTime(2026, 12, 31));
      final updated = item.copyWith(quantity: 4);

      expect(updated.quantity, 4);
      expect(updated.name, item.name);
      expect(updated, isNot(item));
    });

    test('clearOpenedAt remet la date d’ouverture à null', () {
      final opened = yogurtExpiringOn(DateTime(2026, 12, 31))
          .copyWith(openedAt: today);

      expect(opened.isOpened, isTrue);
      expect(opened.copyWith(clearOpenedAt: true).isOpened, isFalse);
    });
  });
}