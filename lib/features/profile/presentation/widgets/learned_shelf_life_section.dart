import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../food/data/shelf_life_providers.dart';
import '../../../food/domain/food_category.dart';
import '../../../food/domain/shelf_life.dart';
import '../../../food/presentation/viewmodels/shelf_life_view_model.dart';

/// Affiche les durées que l'app a apprises, avec un bouton pour tout oublier.
class LearnedShelfLifeSection extends ConsumerWidget {
  const LearnedShelfLifeSection({super.key});

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Oublier ce que l’app a appris ?'),
        content: const Text(
          'Les estimations reviendront aux durées par défaut des catégories.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false)) return;

    final success = await ref.read(shelfLifeViewModelProvider.notifier).reset();
    if (success && context.mounted) {
      context.showSuccessSnackBar('Estimations réinitialisées.');
    }
  }

  static String _describe(FoodCategory category, LearnedShelfLife learned) =>
      '${learned.days} jours au lieu de ${category.defaultShelfLifeDays} · '
      '${learned.samples} correction${learned.samples > 1 ? 's' : ''}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenForErrors(shelfLifeViewModelProvider, context);
    final learned = ref.watch(learnedShelfLifeProvider).value ?? const {};
    final entries = learned.entries.toList()
      ..sort((a, b) => a.key.index.compareTo(b.key.index));
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Ce que l’app a appris', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        if (entries.isEmpty)
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.psychology_outlined),
            title: Text('Rien pour l’instant'),
            subtitle: Text(
              'Corrige ou scanne une date de péremption : '
              'l’app ajustera ses prochaines estimations.',
            ),
          )
        else ...[
          for (final MapEntry(key: category, value: shelfLife) in entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Text(category.emoji, style: const TextStyle(fontSize: 24)),
              title: Text(category.label),
              subtitle: Text(_describe(category, shelfLife)),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _reset(context, ref),
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('Réinitialiser'),
            ),
          ),
        ],
      ],
    );
  }
}