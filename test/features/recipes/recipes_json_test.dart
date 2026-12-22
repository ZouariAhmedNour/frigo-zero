import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/domain/food_item.dart';
import 'package:frigo_zero/features/recipes/data/gemini_recipe_repository.dart';
import 'package:frigo_zero/features/recipes/domain/recipe.dart';

void main() {
  final fridge = [
    FoodItem(
      id: '1',
      name: 'Yaourt nature',
      category: FoodCategory.dairy,
      purchaseDate: DateTime(2026, 12, 19),
      expiryDate: DateTime(2026, 12, 21),
    ),
    FoodItem(
      id: '2',
      name: 'Poulet',
      category: FoodCategory.meat,
      purchaseDate: DateTime(2026, 12, 19),
      expiryDate: DateTime(2026, 12, 21),
    ),
  ];

  test('recale les noms sur le frigo et ignore les aliments inventés', () {
    final result = recipesFromGeminiJson({
      'recipes': [
        {
          'title': 'Poulet mariné au yaourt',
          'emoji': '🍗',
          'minutes': 35,
          'difficulty': 'moyen',
          'usedItems': ['poulet', 'YAOURT NATURE', 'Licorne'],
          'extraIngredients': ['sel', 'cumin'],
          'steps': ['Mélange.', 'Fais cuire.'],
        },
      ],
    }, fridge);

    final recipe = result.recipes.single;
    expect(recipe.usedItems, ['Poulet', 'Yaourt nature']);
    expect(recipe.difficulty, RecipeDifficulty.medium);
  });

  test('ignore les recettes sans étapes et borne la durée', () {
    final result = recipesFromGeminiJson({
      'recipes': [
        {'title': 'Vide', 'steps': <String>[]},
        {'title': 'Marathon', 'minutes': 9999, 'steps': ['Attends.']},
      ],
    }, fridge);

    expect(result.recipes, hasLength(1));
    expect(result.recipes.single.minutes, 240);
  });
}