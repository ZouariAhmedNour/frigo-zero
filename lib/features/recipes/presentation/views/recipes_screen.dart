import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../food/domain/food_item.dart';
import '../../../food/presentation/food_asset.dart';
import '../../../food/presentation/freshness_style.dart';
import '../../../food/presentation/viewmodels/food_actions_view_model.dart';
import '../../domain/recipe.dart';
import '../viewmodels/recipes_view_model.dart';

class RecipesScreen extends ConsumerWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenForErrors(foodActionsViewModelProvider, context);
    final urgent = ref.watch(urgentFoodItemsProvider);
    final state = ref.watch(recipesViewModelProvider);
    final viewModel = ref.read(recipesViewModelProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recettes anti-gaspi'),
        actions: [
          IconButton(
            tooltip: 'Autres idées',
            onPressed: state.isLoading || urgent.isEmpty ? null : viewModel.refresh,
            icon: const Icon(Icons.autorenew_rounded),
          ),
        ],
      ),
      body: urgent.isEmpty
          ? const EmptyView(
              emoji: '🎉',
              title: "Rien d'urgent dans ton frigo",
              message: 'Les idées de recettes apparaîtront quand un aliment '
                  'approchera de sa date.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'À cuisiner en priorité',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in urgent)
                      Chip(
                        avatar: Image.asset(FoodAsset.resolve(item).path),
                        label: Text('${item.name} · ${expiryLabel(item)}'),
                        side: BorderSide(color: item.freshness().color),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                ...switch (state) {
                  AsyncData(:final value) => [
                      if (!value.usedAi)
                        const _InfoBanner(
                          '⚡ Idées simplifiées (IA indisponible). '
                          'Réessaie plus tard pour des recettes personnalisées.',
                        ),
                      for (final (index, recipe) in value.recipes.indexed)
                        RecipeCard(recipe: recipe, fridgeItems: urgent)
                            .animate()
                            .fadeIn(delay: (120 * index).ms)
                            .slideY(begin: 0.1),
                    ],
                  AsyncError(:final error) => [
                      ErrorView(
                        message: failureMessage(error),
                        onRetry: viewModel.refresh,
                      ),
                    ],
                  _ => [const _CookingLoader()],
                },
              ],
            ),
    );
  }
}

class RecipeCard extends ConsumerWidget {
  const RecipeCard({super.key, required this.recipe, required this.fridgeItems});

  final Recipe recipe;
  final List<FoodItem> fridgeItems;

  Future<void> _markCooked(
    BuildContext context,
    WidgetRef ref,
    List<FoodItem> used,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Bravo ! 👩‍🍳'),
        content: Text(
          'Retirer du frigo les aliments utilisés ?\n\n'
          '${used.map((item) => '• ${item.name}').join('\n')}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Non'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !context.mounted) return;

    final actions = ref.read(foodActionsViewModelProvider.notifier);
    for (final item in used) {
      await actions.delete(item.id);
    }
    if (context.mounted) {
      context.showSuccessSnackBar(
        used.length == 1
            ? '1 aliment sauvé du gaspillage 🌱'
            : '${used.length} aliments sauvés du gaspillage 🌱',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final used = [
      for (final item in fridgeItems)
        if (recipe.usedItems.contains(item.name)) item,
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Text(recipe.emoji, style: const TextStyle(fontSize: 32)),
        title: Text(
          recipe.title,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '⏱ ${recipe.minutes} min · ${recipe.difficulty.label}'
          '${used.isEmpty ? '' : ' · ${used.map((item) => item.name).join(', ')}'}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (used.isNotEmpty) ...[
            Text('Du frigo', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final item in used)
                  Chip(
                    avatar: Image.asset(FoodAsset.resolve(item).path),
                    label: Text(item.name),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (recipe.extraIngredients.isNotEmpty) ...[
            Text('À ajouter', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(recipe.extraIngredients.join(' · ')),
            const SizedBox(height: 12),
          ],
          Text('Étapes', style: theme.textTheme.titleSmall),
          for (final (index, step) in recipe.steps.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: CircleAvatar(radius: 13, child: Text('${index + 1}')),
              title: Text(step),
            ),
          if (recipe.tip != null) ...[
            const SizedBox(height: 8),
            Text('💡 ${recipe.tip}', style: theme.textTheme.bodySmall),
          ],
          if (used.isNotEmpty) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _markCooked(context, ref, used),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text("J'ai cuisiné cette recette"),
            ),
          ],
        ],
      ),
    );
  }
}

class _CookingLoader extends StatelessWidget {
  const _CookingLoader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Text('👩‍🍳', style: TextStyle(fontSize: 64))
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .rotate(begin: -0.05, end: 0.05, duration: 500.ms),
          const SizedBox(height: 16),
          const Text('Gemini prépare des idées avec ton frigo…'),
        ],
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: scheme.onTertiaryContainer)),
    );
  }
}