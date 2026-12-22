/// Catégories d'aliments, avec libellé, emoji et durée de conservation
/// par défaut (en jours) utilisée pour estimer la date de péremption.
enum FoodCategory {
  dairy('Produits laitiers', '🥛', 10),
  eggs('Œufs', '🥚', 21),
  meat('Viande', '🍗', 2),
  fish('Poisson', '🐟', 2),
  vegetables('Légumes', '🥦', 7),
  fruits('Fruits', '🍎', 7),
  drinks('Boissons', '🧃', 7),
  leftovers('Restes', '🍲', 3),
  condiments('Sauces et condiments', '🫙', 30),
  other('Autre', '📦', 7);

  const FoodCategory(this.label, this.emoji, this.defaultShelfLifeDays);

  /// Date de péremption estimée : date d'achat + durée de la catégorie.
  DateTime estimateExpiry(DateTime purchaseDate) => DateTime(
        purchaseDate.year,
        purchaseDate.month,
        purchaseDate.day + defaultShelfLifeDays,
      );

  final String label;
  final String emoji;
  final int defaultShelfLifeDays;

  /// Retrouve une catégorie à partir de son nom stocké (`'dairy'`…).
  /// Valeur inconnue ou absente → [FoodCategory.other].
  static FoodCategory fromName(String? name) =>
      values.asNameMap()[name] ?? FoodCategory.other;
}