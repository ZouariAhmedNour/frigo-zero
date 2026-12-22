import '../../../core/error/result.dart';
import '../../food/domain/food_item.dart';
import '../domain/recipe.dart';
import '../domain/recipe_repository.dart';

/// Essaie Gemini, puis les recettes de secours.
class FallbackRecipeRepository implements RecipeRepository {
  FallbackRecipeRepository(this._primary, this._fallback);

  final RecipeRepository _primary;
  final RecipeRepository _fallback;

  @override
  Future<Result<RecipeSuggestions>> suggest(
    List<FoodItem> items, {
    bool forceRefresh = false,
  }) async {
    final result = await _primary.suggest(items, forceRefresh: forceRefresh);
    return result.isOk
        ? result
        : _fallback.suggest(items, forceRefresh: forceRefresh);
  }
}

/// Garde en mémoire les recettes déjà générées pour les mêmes aliments :
/// rouvrir l'écran n'appelle pas Gemini une 2e fois (rapide, et économise
/// le quota).
class CachedRecipeRepository implements RecipeRepository {
  CachedRecipeRepository(this._inner);

  final RecipeRepository _inner;
  final _cache = <String, RecipeSuggestions>{};

  @override
  Future<Result<RecipeSuggestions>> suggest(
    List<FoodItem> items, {
    bool forceRefresh = false,
  }) async {
    final key = cacheKeyFor(items);
    final cached = _cache[key];
    if (cached != null && !forceRefresh) return Result.ok(cached);

    final result = await _inner.suggest(items, forceRefresh: forceRefresh);
    // On ne met en cache que les recettes de l'IA (pas celles de secours).
    if (result case Ok(:final value) when value.usedAi) _cache[key] = value;
    return result;
  }

  /// Même liste d'aliments (et mêmes dates) → même clé.
  static String cacheKeyFor(List<FoodItem> items) => (items
          .map((item) => '${item.id}:${item.effectiveExpiryDate.toIso8601String()}')
          .toList()
        ..sort())
      .join('|');
}