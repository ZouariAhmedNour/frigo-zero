import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/theme/app_theme.dart';
import 'package:frigo_zero/features/food/data/food_providers.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/food/domain/food_item.dart';
import 'package:frigo_zero/features/food/presentation/views/inventory_screen.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpInventory(WidgetTester tester, List<FoodItem> items) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [foodItemsProvider.overrideWith((ref) => Stream.value(items))],
      child: MaterialApp(theme: AppTheme.light, home: const InventoryScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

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
  testWidgets('affiche les aliments de la base', (tester) async {
    await _pumpInventory(tester, [
      _item('1', 'Yaourt', 1),
      _item('2', 'Fromage', 12),
    ]);

    expect(find.text('Yaourt'), findsOneWidget);
    expect(find.text('Fromage'), findsOneWidget);
    expect(find.text('J-1'), findsOneWidget);
  });

  testWidgets('le filtre « Urgents » ne garde que les urgents', (tester) async {
    await _pumpInventory(tester, [
      _item('1', 'Yaourt', 1),
      _item('2', 'Fromage', 12),
    ]);

    await tester.tap(find.textContaining('Urgents'));
    await tester.pumpAndSettle();

    expect(find.text('Yaourt'), findsOneWidget);
    expect(find.text('Fromage'), findsNothing);
  });

  testWidgets('affiche un état vide sans aliment', (tester) async {
    await _pumpInventory(tester, const []);

    expect(find.text('Ton frigo est vide'), findsOneWidget);
  });
}