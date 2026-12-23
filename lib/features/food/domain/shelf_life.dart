import 'food_category.dart';
import 'food_item.dart';

/// Durée de conservation apprise pour une catégorie.
class LearnedShelfLife {
  const LearnedShelfLife({required this.days, required this.samples});

  /// Point de départ : la durée par défaut de la catégorie, sans correction.
  factory LearnedShelfLife.initial(FoodCategory category) =>
      LearnedShelfLife(days: category.defaultShelfLifeDays, samples: 0);

  final int days;

  /// Nombre de corrections déjà prises en compte.
  final int samples;

  /// Au-delà, les anciennes corrections ne pèsent plus davantage :
  /// l'app reste capable de s'adapter si les habitudes changent.
  static const maxWeight = 5;

  /// Intègre une nouvelle observation (moyenne pondérée).
  /// La valeur par défaut compte comme une première observation.
  LearnedShelfLife learn(int observedDays) {
    final weight = samples == 0 ? 1 : (samples < maxWeight ? samples : maxWeight);
    return LearnedShelfLife(
      days: ((days * weight + observedDays) / (weight + 1)).round(),
      samples: samples + 1,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LearnedShelfLife && other.days == days && other.samples == samples;

  @override
  int get hashCode => Object.hash(days, samples);

  @override
  String toString() => 'LearnedShelfLife($days j, $samples)';
}

/// Durée réelle (achat → péremption) d'un aliment dont la date vient de
/// l'utilisateur ou de l'emballage. `null` si la date est estimée ou absurde.
int? observedShelfLifeDays(FoodItem item) {
  if (item.expirySource == ExpirySource.estimated) return null;
  final days =
      _dateOnly(item.expiryDate).difference(_dateOnly(item.purchaseDate)).inDays;
  return days >= 1 && days <= 365 ? days : null;
}

/// Faut-il apprendre de cet enregistrement ? Oui pour un nouvel aliment
/// avec une vraie date, ou si la date / la catégorie vient de changer
/// (renommer un aliment ne doit pas compter deux fois la même correction).
bool shouldLearnFrom(FoodItem item, {FoodItem? previous}) {
  if (observedShelfLifeDays(item) == null) return false;
  if (previous == null) return true;
  return previous.expiryDate != item.expiryDate ||
      previous.purchaseDate != item.purchaseDate ||
      previous.category != item.category ||
      previous.expirySource != item.expirySource;
}

/// Estime les dates de péremption avec les durées apprises,
/// ou celles de la catégorie à défaut.
class ShelfLifeEstimator {
  const ShelfLifeEstimator([this.learned = const {}]);

  final Map<FoodCategory, LearnedShelfLife> learned;

  bool isLearned(FoodCategory category) => learned.containsKey(category);

  int daysFor(FoodCategory category) =>
      learned[category]?.days ?? category.defaultShelfLifeDays;

  LearnedShelfLife current(FoodCategory category) =>
      learned[category] ?? LearnedShelfLife.initial(category);

  DateTime estimate(FoodCategory category, DateTime purchaseDate) => DateTime(
        purchaseDate.year,
        purchaseDate.month,
        purchaseDate.day + daysFor(category),
      );
}

DateTime _dateOnly(DateTime date) => DateTime.utc(date.year, date.month, date.day);