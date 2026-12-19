import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/app.dart';

void main() {
  testWidgets("L'app démarre sur l'écran du frigo", (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FrigoZeroApp()));
    await tester.pumpAndSettle();

    expect(find.text('Frigo Zéro'), findsOneWidget);
    expect(find.text('Mon frigo'), findsOneWidget);
  });
}