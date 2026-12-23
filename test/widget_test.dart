import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/app.dart';
import 'package:frigo_zero/core/network/connectivity_provider.dart';
import 'package:frigo_zero/core/settings/key_value_store.dart';
import 'package:frigo_zero/core/settings/settings_providers.dart';
import 'package:frigo_zero/features/auth/data/auth_providers.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  bool online = true,
  bool onboardingDone = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isOnlineProvider.overrideWith((ref) => Stream.value(online)),
        // Personne de connecté : le router doit afficher l'écran de connexion.
        authStateProvider.overrideWith((ref) => Stream.value(null)),
        keyValueStoreProvider.overrideWithValue(
          MemoryKeyValueStore({SettingsKeys.onboardingDone: onboardingDone}),
        ),
      ],
      child: const FrigoZeroApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Sans session, le router affiche la connexion', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Bon retour !'), findsOneWidget);
    expect(find.text('Continuer avec Google'), findsOneWidget);
    expect(find.textContaining('Hors ligne'), findsNothing);
  });

  testWidgets('Affiche la bannière quand il n’y a pas de réseau', (tester) async {
    await _pumpApp(tester, online: false);

    expect(find.textContaining('Hors ligne'), findsOneWidget);
  });

  testWidgets('Premier lancement : présentation, puis connexion', (tester) async {
    await _pumpApp(tester, onboardingDone: false);
    expect(find.text('Ton frigo en 3D'), findsOneWidget);

    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();

    expect(find.text('Bon retour !'), findsOneWidget);
  });
}