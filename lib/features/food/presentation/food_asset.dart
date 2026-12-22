import '../domain/food_category.dart';
import '../domain/food_item.dart';

/// Illustrations 3D des aliments (Microsoft Fluent Emoji 3D, licence MIT).
///
/// L'illustration est déduite du nom (« Yaourt nature » → yaourt), sinon
/// de la catégorie. L'ordre des valeurs compte : les mots-clés les plus
/// précis passent en premier (« jus de pomme » avant « pomme »,
/// « pomme de terre » avant « pomme »).
enum FoodAsset {
  juice('juice', ['jus', 'boisson', 'soda', 'limonade', 'nectar', 'smoothie']),
  bottle('bottle', ['bouteille', 'eau']),
  jar('jar', [
    'sauce', 'confiture', 'moutarde', 'harissa', 'mayonnaise', 'ketchup',
    'miel', 'pate a tartiner', 'cornichon', 'olive',
  ]),
  canned('canned', ['conserve', 'boite']),
  leftovers('leftovers', [
    'reste', 'restes', 'plat', 'soupe', 'couscous', 'gratin', 'lasagne',
    'ragout', 'chorba',
  ]),
  salad('salad', ['taboule', 'salade composee', 'salade de']),
  iceCream('ice_cream', ['glace', 'sorbet']),
  custard('custard', ['yaourt', 'yogourt', 'flan', 'dessert', 'creme']),
  milk('milk', ['lait', 'lben', 'leben', 'rayeb']),
  butter('butter', ['beurre', 'margarine']),
  cheese('cheese', [
    'fromage', 'gruyere', 'emmental', 'mozzarella', 'ricotta', 'camembert',
    'cheddar', 'feta', 'parmesan',
  ]),
  egg('egg', ['oeuf']),
  bacon('bacon', ['bacon', 'lardon', 'jambon', 'salami', 'charcuterie']),
  poultry('poultry', ['poulet', 'dinde', 'escalope', 'volaille', 'cuisse']),
  meat('meat', [
    'steak', 'boeuf', 'viande', 'agneau', 'veau', 'hache', 'merguez',
    'saucisse', 'kefta',
  ]),
  shrimp('shrimp', ['crevette', 'calamar', 'seiche', 'poulpe', 'fruits de mer']),
  fish('fish', [
    'poisson', 'thon', 'saumon', 'sardine', 'dorade', 'loup', 'merlan',
  ]),
  potato('potato', ['pomme de terre', 'pommes de terre', 'patate']),
  carrot('carrot', ['carotte']),
  broccoli('broccoli', ['brocoli', 'chou']),
  leafyGreen('leafy_green', [
    'salade', 'laitue', 'epinard', 'persil', 'coriandre', 'menthe', 'blette',
    'roquette', 'basilic',
  ]),
  tomato('tomato', ['tomate']),
  cucumber('cucumber', ['concombre', 'courgette']),
  bellPepper('bell_pepper', ['poivron', 'piment']),
  eggplant('eggplant', ['aubergine']),
  onion('onion', ['oignon', 'echalote']),
  garlic('garlic', ['ail']),
  avocado('avocado', ['avocat']),
  apple('apple', ['pomme']),
  banana('banana', ['banane']),
  grapes('grapes', ['raisin']),
  strawberry('strawberry', ['fraise', 'framboise', 'myrtille']),
  lemon('lemon', ['citron']),
  orange('orange', ['orange', 'clementine', 'mandarine']),
  pear('pear', ['poire']),
  watermelon('watermelon', ['pasteque', 'melon']),
  bread('bread', ['pain', 'baguette', 'brioche']),
  package('package', []);

  const FoodAsset(this.file, this.keywords);

  final String file;
  final List<String> keywords;

  String get path => 'assets/food/$file.png';

   /// Modèle 3D interactif (Kenney Food Kit, CC0), s'il a été ajouté au projet.
  String get modelPath => 'assets/models/$file.glb';

  /// Illustration d'un aliment : d'après son nom, sinon sa catégorie.
  static FoodAsset resolve(FoodItem item) =>
      fromName(item.name) ?? forCategory(item.category);

  static FoodAsset? fromName(String name) {
    final words = _normalize(name)
        .split(RegExp('[^a-z]+'))
        .where((word) => word.isNotEmpty)
        .toList();
    final text = words.join(' ');

    for (final asset in values) {
      if (asset._matches(text, words)) return asset;
    }
    return null;
  }

  static FoodAsset forCategory(FoodCategory category) => switch (category) {
        FoodCategory.dairy => FoodAsset.milk,
        FoodCategory.eggs => FoodAsset.egg,
        FoodCategory.meat => FoodAsset.meat,
        FoodCategory.fish => FoodAsset.fish,
        FoodCategory.vegetables => FoodAsset.broccoli,
        FoodCategory.fruits => FoodAsset.apple,
        FoodCategory.drinks => FoodAsset.juice,
        FoodCategory.leftovers => FoodAsset.leftovers,
        FoodCategory.condiments => FoodAsset.jar,
        FoodCategory.other => FoodAsset.package,
      };

  /// Un mot-clé simple doit correspondre à un mot entier (ou son pluriel) :
  /// « lait » ne doit pas reconnaître « laitue ».
  bool _matches(String text, List<String> words) => keywords.any(
        (keyword) => keyword.contains(' ')
            ? ' $text '.contains(' $keyword ')
            : words.any(
                (word) =>
                    word == keyword ||
                    word == '${keyword}s' ||
                    word == '${keyword}x',
              ),
      );

  static const _accents = {
    'à': 'a', 'â': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u',
    'ç': 'c', 'œ': 'oe', 'æ': 'ae',
  };

  /// Minuscules et sans accents : « Œufs » → « oeufs ».
  static String _normalize(String text) {
    final buffer = StringBuffer();
    for (final char in text.toLowerCase().split('')) {
      buffer.write(_accents[char] ?? char);
    }
    return buffer.toString();
  }
}