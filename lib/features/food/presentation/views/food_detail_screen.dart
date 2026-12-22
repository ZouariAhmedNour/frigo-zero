import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../data/food_providers.dart';
import '../../domain/food_item.dart';
import '../food_asset.dart';
import '../freshness_style.dart';
import '../viewmodels/food_actions_view_model.dart';
import '../widgets/food_3d_view.dart';
import '../widgets/freshness_badge.dart';

/// Fiche d'un aliment avec son modèle 3D interactif.
class FoodDetailScreen extends ConsumerWidget {
  const FoodDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenForErrors(foodActionsViewModelProvider, context);

    return switch (ref.watch(foodItemProvider(itemId))) {
      AsyncData(value: final FoodItem item) => _FoodDetails(item: item),
      AsyncData() => Scaffold(
          appBar: AppBar(),
          body: const EmptyView(
            emoji: '🤷',
            title: 'Aliment introuvable',
            message: 'Il a peut-être été supprimé.',
          ),
        ),
      AsyncError(:final error) => Scaffold(
          appBar: AppBar(),
          body: ErrorView(message: failureMessage(error)),
        ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

class _FoodDetails extends ConsumerWidget {
  const _FoodDetails({required this.item});

  final FoodItem item;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cet aliment ?'),
        content: Text('« ${item.name} » sera retiré du frigo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !context.mounted) return;

    // On quitte la fiche avant que le flux temps réel ne signale la suppression.
    final actions = ref.read(foodActionsViewModelProvider.notifier);
    context.showSuccessSnackBar('« ${item.name} » supprimé.');
    context.pop();
    unawaited(actions.delete(item.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = item.freshness().color;
    final source = switch (item.expirySource) {
      ExpirySource.estimated => 'estimée',
      ExpirySource.scanned => 'lue sur l’emballage',
      ExpirySource.manual => 'saisie',
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(item.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Modifier',
            onPressed: () => context.push(Routes.item(item.id)),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        children: [
          Container(
            height: 320,
            margin: const EdgeInsets.all(16),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0.22),
                  theme.colorScheme.surfaceContainerLow,
                ],
              ),
            ),
            child: Food3DView(asset: FoodAsset.resolve(item)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    FreshnessBadge(item: item),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.category.emoji} ${item.category.label}'
                  '${item.quantity > 1 ? ' · × ${item.quantity}' : ''}',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                _InfoTile(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Acheté le',
                  value: formatDate(item.purchaseDate),
                ),
                _InfoTile(
                  icon: Icons.event_outlined,
                  label: 'Expire le',
                  value: '${formatDate(item.expiryDate)} (date $source)',
                ),
                _InfoTile(
                  icon: Icons.lock_open_rounded,
                  label: 'Ouverture',
                  value: item.openedAt == null
                      ? 'Pas encore ouvert'
                      : 'Ouvert le ${formatDate(item.openedAt!)}',
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: () => ref
                      .read(foodActionsViewModelProvider.notifier)
                      .toggleOpened(item),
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
                  onPressed: () => _delete(context, ref),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Supprimer'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}