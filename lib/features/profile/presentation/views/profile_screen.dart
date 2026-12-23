import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../auth/data/auth_providers.dart';
import '../../../auth/presentation/widgets/sign_out_button.dart';
import '../../../food/presentation/viewmodels/inventory_view_model.dart';
import '../viewmodels/avatar_view_model.dart';
import '../viewmodels/edit_name_view_model.dart';
import '../widgets/edit_name_dialog.dart';
import '../widgets/profile_avatar.dart';
import '../../../../core/notifications/reminder_sync.dart';
import '../../../food/data/food_providers.dart';
import '../../../../core/settings/settings_providers.dart';
import '../widgets/learned_shelf_life_section.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _changePhoto(BuildContext context, WidgetRef ref) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Prendre une photo'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choisir dans la galerie'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    // Réduite sur le téléphone avant l'envoi : plus rapide, moins de données.
    final picked = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.front,
    );
    if (picked == null) return;

    final success =
        await ref.read(avatarViewModelProvider.notifier).upload(picked.path);
    if (success && context.mounted) {
      context.showSuccessSnackBar('Photo de profil mise à jour.');
    }
  }

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => EditNameDialog(initialName: currentName),
    );
    if (newName == null || newName == currentName) return;

    final success =
        await ref.read(editNameViewModelProvider.notifier).save(newName);
    if (success && context.mounted) {
      context.showSuccessSnackBar('Nom mis à jour.');
    }
  }

   Future<void> _testReminder(BuildContext context, WidgetRef ref) async {
    final service = ref.read(notificationServiceProvider);
    if (!await service.requestPermission()) {
      if (context.mounted) {
        context.showErrorSnackBar(
          'Active les notifications de Frigo Zéro dans les réglages Android.',
        );
      }
      return;
    }

    final items = switch (ref.read(foodItemsProvider)) {
      AsyncData(:final value) => value,
      _ => const [],
    };
    if (items.isEmpty) {
      if (context.mounted) {
        context.showErrorSnackBar('Ajoute d’abord un aliment au frigo.');
      }
      return;
    }

    final mostUrgent = [...items]
      ..sort((a, b) => a.effectiveExpiryDate.compareTo(b.effectiveExpiryDate));
    await service.scheduleDemo(
      itemId: mostUrgent.first.id,
      name: mostUrgent.first.name,
    );
    if (context.mounted) {
      context.showSuccessSnackBar(
        'Rappel dans 10 secondes : tu peux fermer l’app ! ⏰',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenForErrors(avatarViewModelProvider, context);
    ref.listenForErrors(editNameViewModelProvider, context);

    final user = switch (ref.watch(authStateProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final progress = ref.watch(avatarUploadProgressProvider);
    final isSavingName = ref.watch(editNameViewModelProvider).isLoading;
    final counts = ref.watch(inventoryCountsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final theme = Theme.of(context);
    final displayName = user.displayName?.trim() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: const [SignOutButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ProfileAvatar(
              name: displayName,
              photoUrl: user.photoUrl,
              progress: progress,
              onTap: progress == null ? () => _changePhoto(context, ref) : null,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  displayName.isEmpty ? 'Sans nom' : displayName,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Modifier le nom',
                onPressed: isSavingName
                    ? null
                    : () => _editName(context, ref, displayName),
                icon: isSavingName
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          Text(
            user.email,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (user.emailVerified) ...[
            const SizedBox(height: 8),
            const Center(
              child: Chip(
                avatar: Icon(Icons.verified_rounded, color: AppColors.fresh),
                label: Text('Email vérifié'),
              ),
            ),
          ],
          const SizedBox(height: 32),
          Text('Mon frigo', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  emoji: '🧊',
                  value: counts[InventoryFilter.all] ?? 0,
                  label: 'Aliments',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  emoji: '⏰',
                  value: counts[InventoryFilter.urgent] ?? 0,
                  label: 'Urgents',
                ),
              ),
              const SizedBox(width: 12),
                           Expanded(
                child: _StatCard(
                  emoji: '🗑️',
                  value: counts[InventoryFilter.expired] ?? 0,
                  label: 'Périmés',
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text('Rappels', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.notifications_active_outlined),
            title: Text('Rappels de péremption'),
            subtitle: Text('2 jours avant et le jour J, à 9 h'),
          ),
          OutlinedButton.icon(
            onPressed: () => _testReminder(context, ref),
            icon: const Icon(Icons.timer_outlined),
            label: const Text('Tester un rappel dans 10 secondes'),
          ),
          const SizedBox(height: 32),
          Text('Apparence', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto_outlined),
                label: Text('Auto'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode_outlined),
                label: Text('Clair'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode_outlined),
                label: Text('Sombre'),
              ),
            ],
            selected: {themeMode},
            onSelectionChanged: (selection) =>
                ref.read(themeModeProvider.notifier).select(selection.first),
          ),
          const SizedBox(height: 32),
          const LearnedShelfLifeSection(),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.emoji,
    required this.value,
    required this.label,
  });

  final String emoji;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}