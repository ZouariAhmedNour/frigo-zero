import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/features/food/data/firestore_shelf_life_repository.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/domain/food_item.dart';
import 'package:frigo_zero/features/food/domain/shelf_life.dart';

void main() {
  FoodItem yogurt({
    DateTime? expiry,
    ExpirySource source = ExpirySource.manual,
    String id = '',
  }) =>
      FoodItem(
        id: id,
        name: 'Yaourt',
        category: FoodCategory.dairy,
        purchaseDate: DateTime(2026, 12, 19),
        expiryDate: expiry ?? DateTime(2026, 12, 31),
        expirySource: source,
      );

  group('LearnedShelfLife.learn', () {
    test('la valeur par défaut compte comme une première observation', () {
      final learned = LearnedShelfLife.initial(FoodCategory.dairy).learn(14);
      expect(learned, const LearnedShelfLife(days: 12, samples: 1));
    });

    test('converge vers les corrections répétées', () {
      var learned = LearnedShelfLife.initial(FoodCategory.dairy);
      for (var i = 0; i < 3; i++) {
        learned = learned.learn(14);
      }
      expect(learned, const LearnedShelfLife(days: 13, samples: 3));
    });

    test('le poids des anciennes corrections est plafonné', () {
      const old = LearnedShelfLife(days: 10, samples: 20);
      // (10 × 5 + 16) / 6 = 11
      expect(old.learn(16), const LearnedShelfLife(days: 11, samples: 21));
    });
  });

  group('observedShelfLifeDays', () {
    test('calcule la durée réelle d’une date saisie', () {
      expect(observedShelfLifeDays(yogurt()), 12);
    });

    test('ignore les dates estimées et absurdes', () {
      expect(observedShelfLifeDays(yogurt(source: ExpirySource.estimated)), isNull);
      expect(observedShelfLifeDays(yogurt(expiry: DateTime(2026, 12, 19))), isNull);
    });
  });

  group('shouldLearnFrom', () {
    test('apprend d’un nouvel aliment avec une vraie date', () {
      expect(shouldLearnFrom(yogurt()), isTrue);
    });

    test('ne compte pas deux fois la même correction', () {
      final saved = yogurt(id: '1');
      expect(shouldLearnFrom(saved, previous: saved), isFalse);
      expect(
        shouldLearnFrom(
          saved.copyWith(expiryDate: DateTime(2027, 1, 2)),
          previous: saved,
        ),
        isTrue,
      );
    });
  });

  test('l’estimateur préfère la durée apprise', () {
    const estimator = ShelfLifeEstimator({
      FoodCategory.dairy: LearnedShelfLife(days: 14, samples: 2),
    });
    final purchase = DateTime(2026, 12, 20);

    expect(estimator.estimate(FoodCategory.dairy, purchase), DateTime(2027, 1, 3));
    expect(estimator.estimate(FoodCategory.meat, purchase), DateTime(2026, 12, 22));
  });

  test('le repository Firestore sauvegarde puis réinitialise', () async {
    final repository = FirestoreShelfLifeRepository(FakeFirebaseFirestore(), 'u1');

    await repository.save(
      FoodCategory.dairy,
      const LearnedShelfLife(days: 12, samples: 1),
    );
    expect(await repository.watchLearned().first, {
      FoodCategory.dairy: const LearnedShelfLife(days: 12, samples: 1),
    });

    await repository.reset();
    expect(await repository.watchLearned().first, isEmpty);
  });
}