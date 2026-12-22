import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/food_providers.dart';
import '../../domain/food_item.dart';

/// Filtres de l'inventaire.
enum InventoryFilter {
  all('Tous'),
  urgent('Urgents'),
  soon('Bientôt'),
  fresh('Frais'),
  expired('Périmés');

  const InventoryFilter(this.label);

  final String label;

  bool matches(FoodItem item, [DateTime? now]) => switch (this) {
        InventoryFilter.all => true,
        InventoryFilter.urgent => item.freshness(now) == Freshness.urgent,
        InventoryFilter.soon => item.freshness(now) == Freshness.soon,
        InventoryFilter.fresh => item.freshness(now) == Freshness.fresh,
        InventoryFilter.expired => item.freshness(now) == Freshness.expired,
      };
}

/// Filtre sélectionné (conservé quand on change d'onglet).
final inventoryFilterProvider =
    NotifierProvider<InventoryFilterNotifier, InventoryFilter>(
  InventoryFilterNotifier.new,
);

class InventoryFilterNotifier extends Notifier<InventoryFilter> {
  @override
  InventoryFilter build() => InventoryFilter.all;

  void select(InventoryFilter filter) => state = filter;
}

/// Aliments filtrés, en temps réel.
final filteredFoodItemsProvider =
    Provider.autoDispose<AsyncValue<List<FoodItem>>>((ref) {
  final filter = ref.watch(inventoryFilterProvider);

  return switch (ref.watch(foodItemsProvider)) {
     AsyncData(:final value) => AsyncData(
        value.where(filter.matches).toList()
          ..sort(
            (a, b) => a.effectiveExpiryDate.compareTo(b.effectiveExpiryDate),
          ),
      ),
    AsyncError(:final error, :final stackTrace) =>
      AsyncError(error, stackTrace),
    _ => const AsyncLoading(),
  };
});

/// Nombre d'aliments par filtre (affiché dans les puces).
final inventoryCountsProvider =
    Provider.autoDispose<Map<InventoryFilter, int>>((ref) {
  final items = switch (ref.watch(foodItemsProvider)) {
    AsyncData(:final value) => value,
    _ => const <FoodItem>[],
  };
  return {
    for (final filter in InventoryFilter.values)
      filter: items.where(filter.matches).length,
  };
});