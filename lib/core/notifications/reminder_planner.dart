import '../../features/food/domain/food_item.dart';

/// Un rappel à programmer.
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.itemId,
    required this.title,
    required this.body,
    required this.at,
  });

  final int id;

  /// Aliment à ouvrir quand on touche la notification.
  final String itemId;
  final String title;
  final String body;
  final DateTime at;
}

/// Heure d'envoi des rappels (le matin, avant de faire à manger).
const reminderHour = 9;

/// Android limite le nombre d'alarmes par app : on reste raisonnable.
const maxReminders = 60;

/// Calcule les rappels à programmer : J-2 et jour J à 9 h, pour chaque
/// aliment (date effective, donc « ouvert » compris). Les rappels déjà
/// passés sont ignorés.
List<PlannedReminder> planReminders(List<FoodItem> items, {DateTime? now}) {
  final clock = now ?? DateTime.now();
  final sorted = [...items]
    ..sort((a, b) => a.effectiveExpiryDate.compareTo(b.effectiveExpiryDate));

  final reminders = <PlannedReminder>[];
  for (final (index, item) in sorted.indexed) {
    final expiry = item.effectiveExpiryDate;
    final twoDaysBefore =
        DateTime(expiry.year, expiry.month, expiry.day - 2, reminderHour);
    final lastDay = DateTime(expiry.year, expiry.month, expiry.day, reminderHour);

    if (twoDaysBefore.isAfter(clock)) {
      reminders.add(
        PlannedReminder(
          id: index * 2,
          itemId: item.id,
          at: twoDaysBefore,
          title: '${item.category.emoji} ${item.name} expire bientôt',
          body: 'Plus que 2 jours ! Ouvre Frigo Zéro pour une idée de recette.',
        ),
      );
    }
    if (lastDay.isAfter(clock)) {
      reminders.add(
        PlannedReminder(
          id: index * 2 + 1,
          itemId: item.id,
          at: lastDay,
          title: '🚨 Dernier jour pour ${item.name}',
          body: "À consommer aujourd'hui pour éviter le gaspillage.",
        ),
      );
    }
  }
  return reminders.take(maxReminders).toList();
}