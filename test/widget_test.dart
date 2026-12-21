import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/app.dart';
import 'package:frigo_zero/core/network/connectivity_provider.dart';
import 'package:frigo_zero/features/auth/data/auth_providers.dart';

Future<void> _pumpApp(WidgetTester tester, {required bool online}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isOnlineProvider.overrideWith((ref) => Stream.value(online)),
        // Personne de connecté : le router doit afficher l'écran de connexion.
        authStateProvider.overrideWith((ref) => Stream.value(null)),
      ],
      child: const FrigoZeroApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Sans session, le router affiche la connexion', (tester) async {
    await _pumpApp(tester, online: true);

    expect(find.text('Bon retour !'), findsOneWidget);
    expect(find.text('Continuer avec Google'), findsOneWidget);
    expect(find.textContaining('Hors ligne'), findsNothing);
  });

  testWidgets('Affiche la bannière quand il n’y a pas de réseau', (tester) async {
    await _pumpApp(tester, online: false);

    expect(find.textContaining('Hors ligne'), findsOneWidget);
  });
}