import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/error/result.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/domain/food_item.dart';
import 'package:frigo_zero/features/recipes/data/local_recipe_repository.dart';
import 'package:frigo_zero/features/recipes/data/recipe_repository_decorators.dart';
import 'package:frigo_zero/features/recipes/domain/recipe.dart';
import 'package:frigo_zero/features/recipes/domain/recipe_repository.dart';
import 'package:frigo_zero/features/recipes/domain/urgent_items.dart';

class _CountingRepository implements RecipeRepository {
  int calls = 0;

  @override
  Future<Result<RecipeSuggestions>> suggest(
    List<FoodItem> items, {
    bool forceRefresh = false,
  }) async {
    calls++;
    return const Result.ok(RecipeSuggestions(recipes: []));
  }
}

void main() {
  final now = DateTime(2026, 12, 20);

  FoodItem item(String id, FoodCategory category, int daysLeft) => FoodItem(
        id: id,
        name: 'Aliment $id',
        category: category,
        purchaseDate: now,
        expiryDate: DateTime(now.year, now.month, now.day + daysLeft),
      );

  test('les aliments périmés ne sont jamais proposés', () {
    final urgent = selectUrgentItems([
      item('perime', FoodCategory.dairy, -1),
      item('urgent', FoodCategory.dairy, 1),
      item('bientot', FoodCategory.dairy, 4),
      item('frais', FoodCategory.dairy, 12),
    ], now: now);

    expect(urgent.map((i) => i.id), ['urgent', 'bientot']);
  });

  test('le cache évite un 2e appel, sauf « Autres idées »', () async {
    final inner = _CountingRepository();
    final cached = CachedRecipeRepository(inner);
    final items = [item('1', FoodCategory.dairy, 1)];

    await cached.suggest(items);
    await cached.suggest(items);
    expect(inner.calls, 1);

    await cached.suggest(items, forceRefresh: true);
    expect(inner.calls, 2);
  });

  test('secours local : des œufs donnent une omelette', () async {
    final result = await LocalRecipeRepository()
        .suggest([item('oeufs', FoodCategory.eggs, 2)]);
    final suggestions = (result as Ok<RecipeSuggestions>).value;

    expect(suggestions.usedAi, isFalse);
    expect(suggestions.recipes.first.title, contains('Omelette'));
  });
}