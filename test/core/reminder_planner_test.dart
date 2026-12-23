import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/notifications/reminder_planner.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/domain/food_item.dart';

void main() {
  final now = DateTime(2026, 12, 20, 18, 0);

  FoodItem expiringOn(String id, DateTime expiry, {DateTime? openedAt}) =>
      FoodItem(
        id: id,
        name: 'Aliment $id',
        category: FoodCategory.dairy,
        purchaseDate: DateTime(2026, 12, 15),
        expiryDate: expiry,
        openedAt: openedAt,
      );

  test('programme J-2 et le jour J à 9 h', () {
    final reminders = planReminders(
      [expiringOn('1', DateTime(2026, 12, 30))],
      now: now,
    );

    expect(reminders.map((r) => r.at), [
      DateTime(2026, 12, 28, 9),
      DateTime(2026, 12, 30, 9),
    ]);
    expect(reminders.every((r) => r.itemId == '1'), isTrue);
  });

  test('ignore les rappels déjà passés et les aliments périmés', () {
    final reminders = planReminders([
      expiringOn('demain', DateTime(2026, 12, 21)), // J-2 déjà passé
      expiringOn('perime', DateTime(2026, 12, 18)),
    ], now: now);

    expect(reminders, hasLength(1));
    expect(reminders.single.title, contains('Dernier jour'));
  });

  test('un aliment ouvert avance ses rappels', () {
    final milk = expiringOn(
      'lait',
      DateTime(2027, 1, 20),
      openedAt: DateTime(2026, 12, 20),
    );

    final reminders = planReminders([milk], now: now);

    // Ouvert le 20 → limite le 23 : rappels le 21 et le 23.
    expect(reminders.first.at, DateTime(2026, 12, 21, 9));
  });

  test('chaque rappel a un identifiant unique', () {
    final reminders = planReminders([
      expiringOn('a', DateTime(2026, 12, 29)),
      expiringOn('b', DateTime(2026, 12, 30)),
    ], now: now);

    expect(reminders.map((r) => r.id).toSet(), hasLength(reminders.length));
  });
}