import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/features/scan/data/expiry_date_parser.dart';

void main() {
  const parser = ExpiryDateParser();
  final now = DateTime(2026, 12, 19);

  DateTime? bestDate(String text) {
    final candidates = parser.parse(text, now: now);
    return candidates.isEmpty ? null : candidates.first.date;
  }

  test('format classique avec mot-clé', () {
    expect(bestDate("A consommer jusqu'au : 31/12/2026"), DateTime(2026, 12, 31));
  });

  test('mot-clé sur la ligne au-dessus, année sur 2 chiffres', () {
    expect(bestDate('A consommer de préférence avant le\n05.01.27'), DateTime(2027, 1, 5));
  });

  test('ignore la date de fabrication', () {
    expect(bestDate('FAB 01/12/2026  EXP 31/12/2026'), DateTime(2026, 12, 31));
  });

  test('mois en lettres', () {
    expect(bestDate('DLC 31 DEC 2026'), DateTime(2026, 12, 31));
  });

  test('mois et année seuls : dernier jour du mois', () {
    expect(bestDate('Best before 02/2027'), DateTime(2027, 2, 28));
  });

  test('ignore les prix et les poids', () {
    expect(bestDate('PRIX 2.900 DT\nPOIDS 500G'), isNull);
  });

  test('refuse une date impossible', () {
    expect(bestDate('DLC 31/02/2027'), isNull);
  });

  test('sans mot-clé, préfère la date future', () {
    expect(bestDate('10/12/2026\n28/12/2026'), DateTime(2026, 12, 28));
  });
}