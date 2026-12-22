import 'food_category.dart';

/// D'où vient la date de péremption d'un aliment.
enum ExpirySource {
  /// Calculée automatiquement (date d'achat + durée de la catégorie).
  estimated,

  /// Lue sur l'emballage par l'OCR.
  scanned,

  /// Saisie ou corrigée par l'utilisateur.
  manual,
}

/// Niveau de fraîcheur, utilisé pour les couleurs et les alertes.
enum Freshness { fresh, soon, urgent, expired }

/// Un aliment du frigo (classe modèle du domaine, sans dépendance Firebase).
class FoodItem {
  const FoodItem({
    this.id = '',
    required this.name,
    required this.category,
    this.quantity = 1,
    required this.purchaseDate,
    required this.expiryDate,
    this.expirySource = ExpirySource.manual,
    this.openedAt,
  });

  /// Identifiant Firestore. Vide tant que l'aliment n'est pas enregistré.
  final String id;
  final String name;
  final FoodCategory category;
  final int quantity;
  final DateTime purchaseDate;
  final DateTime expiryDate;
  final ExpirySource expirySource;

  /// Date d'ouverture (`null` si l'aliment n'est pas encore ouvert).
  final DateTime? openedAt;

  bool get isNew => id.isEmpty;
  bool get isOpened => openedAt != null;
  bool get isEstimated => expirySource == ExpirySource.estimated;

  /// Date limite réelle : un aliment ouvert se conserve moins longtemps.
  /// Ex. lait périmé dans 20 jours, ouvert aujourd'hui → 3 jours.
  DateTime get effectiveExpiryDate {
    final opened = openedAt;
    final days = category.openedShelfLifeDays;
    if (opened == null || days == null) return expiryDate;

    final limit = DateTime(opened.year, opened.month, opened.day + days);
    return limit.isBefore(expiryDate) ? limit : expiryDate;
  }

  /// `true` si l'ouverture a raccourci la date limite.
  bool get isShortenedByOpening => effectiveExpiryDate != expiryDate;

  /// Nombre de jours avant la péremption (négatif si déjà périmé).
  /// [now] est injectable pour les tests.
  int daysLeft([DateTime? now]) {
    final today = _dateOnly(now ?? DateTime.now());
    return _dateOnly(effectiveExpiryDate).difference(today).inDays;
  }

  Freshness freshness([DateTime? now]) {
    final days = daysLeft(now);
    if (days < 0) return Freshness.expired;
    if (days <= 2) return Freshness.urgent;
    if (days <= 5) return Freshness.soon;
    return Freshness.fresh;
  }

  FoodItem copyWith({
    String? id,
    String? name,
    FoodCategory? category,
    int? quantity,
    DateTime? purchaseDate,
    DateTime? expiryDate,
    ExpirySource? expirySource,
    DateTime? openedAt,
    bool clearOpenedAt = false,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      expiryDate: expiryDate ?? this.expiryDate,
      expirySource: expirySource ?? this.expirySource,
      openedAt: clearOpenedAt ? null : (openedAt ?? this.openedAt),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FoodItem &&
          other.id == id &&
          other.name == name &&
          other.category == category &&
          other.quantity == quantity &&
          other.purchaseDate == purchaseDate &&
          other.expiryDate == expiryDate &&
          other.expirySource == expirySource &&
          other.openedAt == openedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    quantity,
    purchaseDate,
    expiryDate,
    expirySource,
    openedAt,
  );

  @override
  String toString() => 'FoodItem($name, J${daysLeft()}, ${category.name})';

  /// Garde seulement l'année, le mois et le jour (en UTC, pour éviter
  /// les décalages d'une heure aux changements d'heure été/hiver).
  static DateTime _dateOnly(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);
}
