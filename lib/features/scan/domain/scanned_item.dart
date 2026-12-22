import '../../food/domain/food_category.dart';
import '../../food/domain/food_item.dart';

/// Un article lu sur le ticket, avant validation par l'utilisateur.
class ScannedItem {
  const ScannedItem({
    required this.name,
    required this.category,
    required this.shelfLifeDays,
    this.quantity = 1,
    this.isFood = true,
  });

  final String name;
  final FoodCategory category;

  /// Durée de conservation estimée à partir de l'achat (en jours).
  final int shelfLifeDays;
  final int quantity;

  /// `false` pour la lessive, le papier toilette… (non rangés au frigo).
  final bool isFood;

  ScannedItem copyWith({FoodCategory? category, int? shelfLifeDays}) =>
      ScannedItem(
        name: name,
        category: category ?? this.category,
        shelfLifeDays: shelfLifeDays ?? this.shelfLifeDays,
        quantity: quantity,
        isFood: isFood,
      );

  /// Convertit l'article en aliment, avec une date de péremption estimée.
  FoodItem toFoodItem(DateTime purchaseDate) => FoodItem(
        name: name,
        category: category,
        quantity: quantity,
        purchaseDate: purchaseDate,
        expiryDate: DateTime(
          purchaseDate.year,
          purchaseDate.month,
          purchaseDate.day + shelfLifeDays,
        ),
        expirySource: ExpirySource.estimated,
      );
}

/// Résultat de l'analyse d'un ticket.
class ReceiptScanResult {
  const ReceiptScanResult({
    required this.items,
    this.purchaseDate,
    this.usedAi = true,
  });

  final List<ScannedItem> items;

  /// Date lue sur le ticket (`null` si introuvable : on prendra aujourd'hui).
  final DateTime? purchaseDate;

  /// `false` si l'analyse simplifiée (hors IA) a été utilisée.
  final bool usedAi;
}