import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/theme/app_theme.dart';
import 'package:frigo_zero/features/food/data/food_providers.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/domain/food_item.dart';
import 'package:frigo_zero/features/food/presentation/food_models_provider.dart';
import 'package:frigo_zero/features/food/presentation/views/food_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('affiche la fiche, avec l’illustration si pas de modèle 3D',
      (tester) async {
    final yogurt = FoodItem(
      id: 'y1',
      name: 'Yaourt nature',
      category: FoodCategory.dairy,
      purchaseDate: DateTime(2026, 12, 19),
      expiryDate: DateTime(2026, 12, 31),
      expirySource: ExpirySource.scanned,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          foodItemProvider.overrideWith((ref, id) => Stream.value(yogurt)),
          // Aucun modèle 3D : pas de WebView pendant le test.
          foodModelPathsProvider.overrideWith((ref) async => <String>{}),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const FoodDetailScreen(itemId: 'y1'),
        ),
      ),
    );
    // L'illustration flotte en boucle : pump() plutôt que pumpAndSettle().
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Yaourt nature'), findsWidgets);
    expect(find.text('31/12/2026 (date lue sur l’emballage)'), findsOneWidget);
    expect(find.text("Je l'ai ouvert"), findsOneWidget);
  });
}