import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/utils/text_normalize.dart';
import '../../food/domain/food_category.dart';
import '../domain/receipt_parser.dart';
import '../domain/scanned_item.dart';

/// Analyse simplifiée, sans IA ni réseau : solution de secours si Gemini
/// est indisponible. Repère les lignes « NOM … PRIX » par expression régulière.
class LocalReceiptParser implements ReceiptParser {
  static final _articleLine = RegExp(r'^(.+?)\s+(\d+[.,]\d{2,3})\s*$');
  static final _quantityLine = RegExp(r'^\s*(\d+)\s*[xX×*]\s*\d');
  static final _date = RegExp(r'(\d{2})[/.-](\d{2})[/.-](\d{4})');

  static const _ignoredWords = {
    'total', 'especes', 'rendu', 'tva', 'carte', 'monnaie', 'ticket',
    'caisse', 'sous', 'cb', 'remise', 'articles', 'merci',
  };

  static const _nonFoodWords = {
    'lessive', 'papier', 'savon', 'shampooing', 'dentifrice', 'eponge',
    'sac', 'detergent', 'javel', 'mouchoir', 'couche',
  };

  static const _categoryWords = {
    FoodCategory.dairy: ['lait', 'yaourt', 'fromage', 'beurre', 'creme', 'gruyere'],
    FoodCategory.eggs: ['oeuf'],
    FoodCategory.meat: ['poulet', 'dinde', 'escalope', 'steak', 'viande', 'hache', 'boeuf', 'agneau'],
    FoodCategory.fish: ['poisson', 'thon', 'saumon', 'sardine', 'crevette'],
    FoodCategory.vegetables: ['tomate', 'carotte', 'courgette', 'salade', 'laitue', 'persil', 'oignon', 'poivron', 'concombre'],
    FoodCategory.fruits: ['pomme', 'banane', 'fraise', 'orange', 'citron', 'raisin', 'poire'],
    FoodCategory.drinks: ['jus', 'eau', 'soda', 'boisson'],
    FoodCategory.condiments: ['sauce', 'moutarde', 'harissa', 'confiture', 'mayonnaise'],
  };

  @override
  Future<Result<ReceiptScanResult>> parse(String receiptText) async {
    final items = <ScannedItem>[];
    DateTime? purchaseDate;

    for (final rawLine in receiptText.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      purchaseDate ??= _parseDate(line);

      // « 2 x 1.450 » sous un article : c'est sa quantité.
      final quantity = _quantityLine.firstMatch(line);
      if (quantity != null) {
        if (items.isNotEmpty) {
          final count = int.parse(quantity.group(1)!).clamp(1, 99).toInt();
          final last = items.removeLast();
          items.add(
            ScannedItem(
              name: last.name,
              category: last.category,
              shelfLifeDays: last.shelfLifeDays,
              quantity: count,
              isFood: last.isFood,
            ),
          );
        }
        continue;
      }

      final article = _articleLine.firstMatch(line);
      if (article == null) continue;

      final name = article.group(1)!.trim();
      final words = wordsOf(name);
      if (words.isEmpty || words.any(_ignoredWords.contains)) continue;

      final category = _guessCategory(words);
      items.add(
        ScannedItem(
          name: _capitalize(name),
          category: category,
          shelfLifeDays: category.defaultShelfLifeDays,
          isFood: !words.any(_nonFoodWords.contains),
        ),
      );
    }

    if (items.isEmpty) {
      return const Result.err(
        ValidationFailure('Aucun article reconnu sur ce ticket.'),
      );
    }
    return Result.ok(
      ReceiptScanResult(
        items: items,
        purchaseDate: purchaseDate,
        usedAi: false,
      ),
    );
  }

  static FoodCategory _guessCategory(List<String> words) {
    for (final entry in _categoryWords.entries) {
      final matches = words.any(
        (word) => entry.value.any((keyword) => word.startsWith(keyword)),
      );
      if (matches) return entry.key;
    }
    return FoodCategory.other;
  }

  static DateTime? _parseDate(String line) {
    final match = _date.firstMatch(line);
    if (match == null) return null;
    return DateTime.tryParse(
      '${match.group(3)}-${match.group(2)}-${match.group(1)}',
    );
  }

  static String _capitalize(String text) {
    final lower = text.toLowerCase();
    return lower.isEmpty ? lower : lower[0].toUpperCase() + lower.substring(1);
  }
}