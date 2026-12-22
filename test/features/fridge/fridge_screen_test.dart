import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/theme/app_theme.dart';
import 'package:frigo_zero/features/food/data/food_providers.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/domain/food_item.dart';
import 'package:frigo_zero/features/fridge/presentation/views/fridge_screen.dart';
import 'package:material_ui/material_ui.dart';

FoodItem _item(String id, String name, int daysLeft) {
  final today = DateUtils.dateOnly(DateTime.now());
  return FoodItem(
    id: id,
    name: name,
    category: FoodCategory.dairy,
    purchaseDate: today,
    expiryDate: DateTime(today.year, today.month, today.day + daysLeft),
  );
}

void main() {
  testWidgets('le post-it compte les urgents et la porte s’ouvre', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          foodItemsProvider.overrideWith(
            (ref) => Stream.value([
              _item('1', 'Yaourt', 1),
              _item('2', 'Fromage', 12),
            ]),
          ),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const FridgeScreen()),
      ),
    );
    // Des animations tournent en boucle (clignotement) :
    // on avance le temps avec pump() au lieu de pumpAndSettle().
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('⚠️ 1 à consommer vite !'), findsOneWidget);

    await tester.tap(find.text('Ouvrir le frigo'));
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Fermer le frigo'), findsOneWidget);
  });
}