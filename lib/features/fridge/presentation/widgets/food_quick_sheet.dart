import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/utils/date_format.dart';
import '../../../food/domain/food_item.dart';
import '../../../food/presentation/food_asset.dart';
import '../../../food/presentation/freshness_style.dart';
import '../../../food/presentation/viewmodels/food_actions_view_model.dart';

/// Panneau d'actions rapides quand on touche un aliment dans le frigo.
Future<void> showFoodQuickSheet(BuildContext context, FoodItem item) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => FoodQuickSheet(item: item),
    );

class FoodQuickSheet extends ConsumerWidget {
  const FoodQuickSheet({super.key, required this.item});

  final FoodItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = item.freshness().color;
    final actions = ref.read(foodActionsViewModelProvider.notifier);
    // Récupérés avant de fermer le panneau (son context disparaît ensuite).
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Image.asset(FoodAsset.resolve(item).path, width: 72, height: 72),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('${item.category.emoji} ${item.category.label}'),
                      const SizedBox(height: 4),
                      Text(
                        'Expire le ${formatDate(item.expiryDate)} · ${expiryLabel(item)}',
                        style: TextStyle(color: color, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
              FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);
                router.push(Routes.food(item.id));
              },
              icon: const Icon(Icons.view_in_ar_rounded),
              label: const Text('Voir la fiche 3D'),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () {
                Navigator.pop(context);
                router.push(Routes.item(item.id));
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Modifier'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                actions.toggleOpened(item);
              },
              icon: const Icon(Icons.lock_open_rounded),
              label: Text(
                item.isOpened ? 'Marquer comme non ouvert' : "Je l'ai ouvert",
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              onPressed: () {
                Navigator.pop(context);
                actions.delete(item.id);
                messenger.showSnackBar(
                  SnackBar(content: Text('« ${item.name} » supprimé')),
                );
              },
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Supprimer'),
            ),
          ],
        ),
      ),
    );
  }
}