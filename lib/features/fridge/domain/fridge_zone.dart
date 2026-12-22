import '../../food/domain/food_category.dart';

/// Zones du frigo, du haut vers le bas, comme dans un vrai réfrigérateur :
/// la zone la plus froide (en bas) accueille la viande et le poisson.
enum FridgeZone {
  top('Haut', {FoodCategory.dairy, FoodCategory.eggs, FoodCategory.condiments}),
  middle('Milieu', {
    FoodCategory.leftovers,
    FoodCategory.drinks,
    FoodCategory.other,
  }),
  bottom('Bas · zone froide', {FoodCategory.meat, FoodCategory.fish}),
  crisper('Bac à légumes', {FoodCategory.vegetables, FoodCategory.fruits});

  const FridgeZone(this.label, this.categories);

  final String label;
  final Set<FoodCategory> categories;

  static FridgeZone of(FoodCategory category) =>
      values.firstWhere((zone) => zone.categories.contains(category));
}