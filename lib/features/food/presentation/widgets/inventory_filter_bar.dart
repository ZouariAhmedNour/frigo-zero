import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../viewmodels/inventory_view_model.dart';

/// Puces de filtre défilantes : « Tous (8) », « Urgents (2) »…
class InventoryFilterBar extends ConsumerWidget {
  const InventoryFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(inventoryFilterProvider);
    final counts = ref.watch(inventoryCountsProvider);

    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: InventoryFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = InventoryFilter.values[index];
          return ChoiceChip(
            label: Text('${filter.label} (${counts[filter] ?? 0})'),
            selected: filter == selected,
            onSelected: (_) =>
                ref.read(inventoryFilterProvider.notifier).select(filter),
          );
        },
      ),
    );
  }
}