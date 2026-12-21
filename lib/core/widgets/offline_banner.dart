import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../network/connectivity_provider.dart';

/// Affiche une bannière en bas de tous les écrans quand l'appareil est hors
/// ligne. Firestore garde les modifications en cache et les synchronise au
/// retour du réseau : on le dit à l'utilisateur.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = switch (ref.watch(isOnlineProvider)) {
      AsyncData(:final value) => value,
      _ => true,
    };
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Expanded(child: child),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: isOnline
              ? const SizedBox(width: double.infinity)
              : Material(
                  color: scheme.errorContainer,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.wifi_off_rounded,
                            size: 20,
                            color: scheme.onErrorContainer,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Hors ligne : tes changements seront '
                              'synchronisés au retour du réseau.',
                              style: TextStyle(color: scheme.onErrorContainer),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}