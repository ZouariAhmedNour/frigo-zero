import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../data/food_providers.dart';
import '../../domain/food_item.dart';
import '../viewmodels/food_actions_view_model.dart';
import '../viewmodels/inventory_view_model.dart';
import '../widgets/food_item_tile.dart';
import '../widgets/food_list_skeleton.dart';
import '../widgets/inventory_filter_bar.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  /// Aliments retirés de la liste par un swipe, en attente de suppression
  /// (un Dismissible doit disparaître de l'écran immédiatement).
  final _hiddenIds = <String>{};

  void _onDismissed(FoodItem item) {
    setState(() => _hiddenIds.add(item.id));
    final actions = ref.read(foodActionsViewModelProvider.notifier);
    actions.delete(item.id);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('« ${item.name} » supprimé'),
          action: SnackBarAction(
            label: 'Annuler',
            onPressed: () async {
              await actions.restore(item);
              if (mounted) setState(() => _hiddenIds.remove(item.id));
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(foodActionsViewModelProvider, context);
    final items = ref.watch(filteredFoodItemsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Inventaire')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.newItem),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ajouter'),
      ),
      body: Column(
        children: [
          const InventoryFilterBar(),
          Expanded(
            child: switch (items) {
              AsyncData(:final value) => _buildList(value),
              AsyncError(:final error) => ErrorView(
                  message: failureMessage(error),
                  onRetry: () => ref.invalidate(foodItemsProvider),
                ),
              _ => const FoodListSkeleton(),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<FoodItem> items) {
    final visible =
        items.where((item) => !_hiddenIds.contains(item.id)).toList();

    if (visible.isEmpty) {
      final isFiltered = ref.watch(inventoryFilterProvider) != InventoryFilter.all;
      return isFiltered
          ? const EmptyView(
              emoji: '🔍',
              title: 'Aucun aliment ici',
              message: 'Essaie un autre filtre.',
            )
          : const EmptyView(
              emoji: '🧊',
              title: 'Ton frigo est vide',
              message: 'Ajoute ton premier aliment avec le bouton « Ajouter ».',
            );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = visible[index];
        return Dismissible(
          key: ValueKey(item.id),
          direction: DismissDirection.endToStart,
          background: const _DeleteBackground(),
          onDismissed: (_) => _onDismissed(item),
          child: FoodItemTile(
            item: item,
            onTap: () => context.push(Routes.food(item.id)),
          )
              .animate()
              .fadeIn(duration: 250.ms, delay: (40 * index).ms)
              .slideX(begin: 0.05),
        );
      },
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
    );
  }
}