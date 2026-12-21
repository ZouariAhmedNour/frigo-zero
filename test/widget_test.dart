import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/app.dart';
import 'package:frigo_zero/core/network/connectivity_provider.dart';

Future<void> _pumpApp(WidgetTester tester, {required bool online}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isOnlineProvider.overrideWith((ref) => Stream.value(online)),
      ],
      child: const FrigoZeroApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("L'app démarre sur l'écran du frigo", (tester) async {
    await _pumpApp(tester, online: true);

    expect(find.text('Frigo Zéro'), findsOneWidget);
    expect(find.text('Mon frigo'), findsOneWidget);
    expect(find.textContaining('Hors ligne'), findsNothing);
  });

  testWidgets('Affiche la bannière quand il n’y a pas de réseau', (tester) async {
    await _pumpApp(tester, online: false);

    expect(find.textContaining('Hors ligne'), findsOneWidget);
  });
}