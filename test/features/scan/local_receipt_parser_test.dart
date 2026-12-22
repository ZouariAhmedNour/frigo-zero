import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/error/result.dart';
import 'package:frigo_zero/features/food/domain/food_category.dart';
import 'package:frigo_zero/features/scan/data/local_receipt_parser.dart';
import 'package:frigo_zero/features/scan/domain/scanned_item.dart';

const _ticket = '''
MARCHE ZITOUNA
Date : 17/12/2026 18:42
Ticket N° 004581   Caisse 02
LAIT DEMI ECREME 1L   2.900
  2 x 1.450
YAOURT NATURE X4   2.200
POULET ENTIER   14.900
LESSIVE LIQUIDE 3L   18.900
TOTAL TND   57.800
ESPECES   58.000
''';

void main() {
  late ReceiptScanResult result;

  setUp(() async {
    final parsed = await LocalReceiptParser().parse(_ticket);
    result = (parsed as Ok<ReceiptScanResult>).value;
  });

  test('extrait les articles et ignore les totaux', () {
    expect(
      result.items.map((item) => item.name),
      ['Lait demi ecreme 1l', 'Yaourt nature x4', 'Poulet entier', 'Lessive liquide 3l'],
    );
    expect(result.usedAi, isFalse);
  });

  test('applique la ligne de quantité à l’article précédent', () {
    expect(result.items.first.quantity, 2);
  });

  test('devine la catégorie et repère le non alimentaire', () {
    expect(result.items[2].category, FoodCategory.meat);
    expect(result.items.last.isFood, isFalse);
  });

  test('lit la date du ticket', () {
    expect(result.purchaseDate, DateTime(2026, 12, 17));
  });
}