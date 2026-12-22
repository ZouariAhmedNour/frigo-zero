/// Catégories d'aliments, avec libellé, emoji, durée de conservation
/// par défaut (en jours) et durée de conservation une fois ouvert.
enum FoodCategory {
  dairy('Produits laitiers', '🥛', 10, openedShelfLifeDays: 3),
  eggs('Œufs', '🥚', 21),
  meat('Viande', '🍗', 2, openedShelfLifeDays: 2),
  fish('Poisson', '🐟', 2, openedShelfLifeDays: 1),
  vegetables('Légumes', '🥦', 7, openedShelfLifeDays: 3),
  fruits('Fruits', '🍎', 7, openedShelfLifeDays: 3),
  drinks('Boissons', '🧃', 7, openedShelfLifeDays: 4),
  leftovers('Restes', '🍲', 3),
  condiments('Sauces et condiments', '🫙', 30, openedShelfLifeDays: 30),
  other('Autre', '📦', 7, openedShelfLifeDays: 5);

  const FoodCategory(
    this.label,
    this.emoji,
    this.defaultShelfLifeDays, {
    this.openedShelfLifeDays,
  });

  final String label;
  final String emoji;
  final int defaultShelfLifeDays;

  /// Durée de conservation après ouverture (`null` : l'ouverture ne change
  /// rien, ex. les œufs ou les restes).
  final int? openedShelfLifeDays;

  /// Date de péremption estimée : date d'achat + durée de la catégorie.
  DateTime estimateExpiry(DateTime purchaseDate) => DateTime(
        purchaseDate.year,
        purchaseDate.month,
        purchaseDate.day + defaultShelfLifeDays,
      );

  /// Retrouve une catégorie à partir de son nom stocké (`'dairy'`…).
  static FoodCategory fromName(String? name) =>
      values.asNameMap()[name] ?? FoodCategory.other;
}