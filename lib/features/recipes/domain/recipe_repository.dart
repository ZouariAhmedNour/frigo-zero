import '../../../core/error/result.dart';
import '../../food/domain/food_item.dart';
import 'recipe.dart';

/// Propose des recettes pour cuisiner des aliments.
abstract interface class RecipeRepository {
  /// [forceRefresh] : ignorer le cache et demander de nouvelles idées.
  Future<Result<RecipeSuggestions>> suggest(
    List<FoodItem> items, {
    bool forceRefresh = false,
  });
}