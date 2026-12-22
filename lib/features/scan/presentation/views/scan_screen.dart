import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../food/domain/food_category.dart';
import '../../../food/presentation/food_asset.dart';
import '../viewmodels/scan_view_model.dart';

class ScanScreen extends ConsumerWidget {
  const ScanScreen({super.key});

  Future<void> _pickAndScan(WidgetRef ref, ImageSource source) async {
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 2048, // assez grand pour que l'OCR lise les petits caractères
      imageQuality: 90,
    );
    if (picked == null) return;
    await ref.read(scanViewModelProvider.notifier).scan(picked.path);
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final count = await ref.read(scanViewModelProvider.notifier).save();
    if (count == 0 || !context.mounted) return;
    context.showSuccessSnackBar(
      count == 1
          ? '1 aliment ajouté à ton frigo 🎉'
          : '$count aliments ajoutés à ton frigo 🎉',
    );
    context.go(Routes.fridge);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(scanViewModelProvider.select((state) => state.failure), (_, failure) {
      if (failure != null) context.showErrorSnackBar(failure.message);
    });
    final state = ref.watch(scanViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner un ticket'),
        actions: [
          if (state.step == ScanStep.review)
            IconButton(
              tooltip: 'Recommencer',
              onPressed: ref.read(scanViewModelProvider.notifier).reset,
              icon: const Icon(Icons.restart_alt_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: switch (state.step) {
            ScanStep.idle => _ScanIntro(
                key: const ValueKey('intro'),
                onCamera: () => _pickAndScan(ref, ImageSource.camera),
                onGallery: () => _pickAndScan(ref, ImageSource.gallery),
              ),
            ScanStep.reading || ScanStep.analyzing => _ScanProgress(
                key: const ValueKey('progress'),
                step: state.step,
              ),
            ScanStep.review || ScanStep.saving => _ReviewList(
                key: const ValueKey('review'),
                state: state,
                onSave: () => _save(context, ref),
              ),
          },
        ),
      ),
    );
  }
}

class _ScanIntro extends StatelessWidget {
  const _ScanIntro({super.key, required this.onCamera, required this.onGallery});

  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('🧾', textAlign: TextAlign.center, style: TextStyle(fontSize: 80))
            .animate(onPlay: (controller) => controller.repeat(reverse: true))
            .moveY(begin: -4, end: 4, duration: 1200.ms),
        const SizedBox(height: 16),
        Text(
          'Scanne ton ticket de caisse',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Les aliments sont reconnus automatiquement et rangés dans ton frigo '
          'avec une date de péremption estimée.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 32),
        FilledButton.icon(
          onPressed: onCamera,
          icon: const Icon(Icons.photo_camera_rounded),
          label: const Text('Prendre le ticket en photo'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: onGallery,
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Choisir une image'),
        ),
        const SizedBox(height: 32),
        for (final tip in const [
          '📏 Ticket bien à plat, sans pli',
          '💡 Une bonne lumière, sans reflet',
          '🖼️ Tout le ticket dans le cadre',
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(tip, style: theme.textTheme.bodyMedium),
          ),
      ],
    );
  }
}

class _ScanProgress extends StatelessWidget {
  const _ScanProgress({super.key, required this.step});

  final ScanStep step;

  @override
  Widget build(BuildContext context) {
    final reading = step == ScanStep.reading;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🧾', style: TextStyle(fontSize: 72))
                .animate(onPlay: (controller) => controller.repeat())
                .shimmer(duration: 1200.ms),
            const SizedBox(height: 24),
            _StepRow(
              label: 'Lecture du texte (ML Kit, sur le téléphone)',
              done: !reading,
            ),
            const SizedBox(height: 12),
            _StepRow(
              label: 'Analyse intelligente (Gemini)',
              done: false,
              active: !reading,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.done, this.active = true});

  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 22,
          child: done
              ? const Icon(Icons.check_circle_rounded, color: Colors.green)
              : active
                  ? const CircularProgressIndicator(strokeWidth: 2.5)
                  : const Icon(Icons.radio_button_unchecked_rounded),
        ),
        const SizedBox(width: 12),
        Flexible(child: Text(label)),
      ],
    );
  }
}

class _ReviewList extends ConsumerWidget {
  const _ReviewList({super.key, required this.state, required this.onSave});

  final ScanState state;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final viewModel = ref.read(scanViewModelProvider.notifier);
    final date = state.purchaseDate;
    final today = DateUtils.dateOnly(DateTime.now());
    final count = state.selectedCount;

    return Column(
      children: [
        if (!state.usedAi)
          Container(
            width: double.infinity,
            color: theme.colorScheme.tertiaryContainer,
            padding: const EdgeInsets.all(12),
            child: Text(
              '⚡ Analyse simplifiée (IA indisponible) : vérifie les catégories.',
              style: TextStyle(color: theme.colorScheme.onTertiaryContainer),
            ),
          ),
        ListTile(
          title: Text(
            '${state.items.length} articles détectés',
            style: theme.textTheme.titleMedium,
          ),
          subtitle: Text(
            date == null
                ? "Date d'achat : aujourd'hui"
                : 'Ticket du ${formatDate(date)}',
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: state.items.length,
            itemBuilder: (context, index) {
              final review = state.items[index];
              final scanned = review.scanned;
              final preview = scanned.toFoodItem(date ?? today);

              return Opacity(
                opacity: review.selected ? 1 : 0.45,
                child: ListTile(
                  onTap: () => viewModel.toggle(index),
                  leading: Image.asset(
                    FoodAsset.resolve(preview).path,
                    width: 44,
                    height: 44,
                  ),
                  title: Text(
                    scanned.quantity > 1
                        ? '${scanned.name} × ${scanned.quantity}'
                        : scanned.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    scanned.isFood
                        ? '${scanned.category.emoji} ${scanned.category.label}'
                            ' · ~${scanned.shelfLifeDays} j'
                        : '🚫 Non alimentaire',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PopupMenuButton<FoodCategory>(
                        tooltip: 'Changer la catégorie',
                        icon: const Icon(Icons.category_outlined),
                        onSelected: (category) =>
                            viewModel.changeCategory(index, category),
                        itemBuilder: (_) => [
                          for (final category in FoodCategory.values)
                            PopupMenuItem(
                              value: category,
                              child: Text('${category.emoji}  ${category.label}'),
                            ),
                        ],
                      ),
                      Checkbox(
                        value: review.selected,
                        onChanged: (_) => viewModel.toggle(index),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: (50 * index).ms).slideX(begin: 0.1);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: LoadingButton(
            label: count <= 1
                ? 'Ajouter $count aliment au frigo'
                : 'Ajouter $count aliments au frigo',
            icon: Icons.kitchen_rounded,
            isLoading: state.step == ScanStep.saving,
            onPressed: count > 0 ? onSave : null,
          ),
        ),
      ],
    );
  }
}