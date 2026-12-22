import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/result.dart';
import '../../../food/data/food_providers.dart';
import '../../../food/domain/food_item.dart';
import '../../data/recipe_providers.dart';
import '../../domain/recipe.dart';
import '../../domain/urgent_items.dart';

/// Aliments à cuisiner en priorité, en temps réel.
final urgentFoodItemsProvider = Provider.autoDispose<List<FoodItem>>(
  (ref) => switch (ref.watch(foodItemsProvider)) {
    AsyncData(:final value) => selectUrgentItems(value),
    _ => const [],
  },
);

final recipesViewModelProvider =
    AsyncNotifierProvider.autoDispose<RecipesViewModel, RecipeSuggestions>(
  RecipesViewModel.new,
);

class RecipesViewModel extends AsyncNotifier<RecipeSuggestions> {
  @override
  Future<RecipeSuggestions> build() async {
    final items = selectUrgentItems(await ref.watch(foodItemsProvider.future));
    return _load(items);
  }

  /// « Autres idées » : ignore le cache.
  Future<void> refresh() async {
    final items = ref.read(urgentFoodItemsProvider);
    state = const AsyncLoading();
    final next = await AsyncValue.guard(() => _load(items, forceRefresh: true));
    if (ref.mounted) state = next;
  }

  Future<RecipeSuggestions> _load(
    List<FoodItem> items, {
    bool forceRefresh = false,
  }) async {
    if (items.isEmpty) return RecipeSuggestions.empty;
    final result = await ref
        .read(recipeRepositoryProvider)
        .suggest(items, forceRefresh: forceRefresh);
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }
}