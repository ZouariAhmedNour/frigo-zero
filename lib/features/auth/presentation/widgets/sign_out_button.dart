import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../viewmodels/sign_out_view_model.dart';

/// Bouton de déconnexion avec confirmation. La redirection vers l'écran
/// de connexion est faite automatiquement par le router.
class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  Future<void> _confirmAndSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text('Tu devras te reconnecter pour accéder à ton frigo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(signOutViewModelProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenForErrors(signOutViewModelProvider, context);
    final isLoading = ref.watch(signOutViewModelProvider).isLoading;

    return IconButton(
      tooltip: 'Se déconnecter',
      icon: const Icon(Icons.logout_rounded),
      onPressed: isLoading ? null : () => _confirmAndSignOut(context, ref),
    );
  }
}