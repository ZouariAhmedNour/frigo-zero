import '../../../core/error/result.dart';
import '../../food/domain/food_category.dart';
import '../../food/domain/food_item.dart';
import '../domain/recipe.dart';
import '../domain/recipe_repository.dart';

/// Recettes de secours, sans IA ni réseau, choisies selon les catégories.
class LocalRecipeRepository implements RecipeRepository {
  @override
  Future<Result<RecipeSuggestions>> suggest(
    List<FoodItem> items, {
    bool forceRefresh = false,
  }) async {
    List<String> namesOf(Set<FoodCategory> categories) => [
          for (final item in items)
            if (categories.contains(item.category)) item.name,
        ];

    final eggs = namesOf({FoodCategory.eggs});
    final vegetables = namesOf({FoodCategory.vegetables});
    final proteins = namesOf({FoodCategory.meat, FoodCategory.fish});
    final smoothie = namesOf({FoodCategory.dairy, FoodCategory.fruits});

    final recipes = <Recipe>[
      if (eggs.isNotEmpty)
        Recipe(
          title: 'Omelette anti-gaspi',
          emoji: '🍳',
          minutes: 15,
          difficulty: RecipeDifficulty.easy,
          usedItems: [...eggs, ...vegetables.take(2)],
          extraIngredients: const ['sel', 'poivre', "huile d'olive"],
          steps: const [
            'Coupe les légumes en petits morceaux.',
            "Fais-les revenir 5 minutes dans un peu d'huile.",
            'Bats les œufs avec le sel et le poivre.',
            'Verse sur les légumes et laisse cuire 5 minutes à feu doux.',
          ],
        ),
      if (proteins.isNotEmpty)
        Recipe(
          title: 'Sauté express',
          emoji: '🍲',
          minutes: 25,
          difficulty: RecipeDifficulty.easy,
          usedItems: [...proteins, ...vegetables.take(2)],
          extraIngredients: const ['ail', 'cumin', "huile d'olive"],
          steps: const [
            'Coupe la viande ou le poisson en morceaux.',
            "Fais revenir l'ail dans l'huile, puis ajoute les morceaux.",
            'Ajoute les légumes et le cumin.',
            "Laisse cuire jusqu'à ce que ce soit bien cuit à cœur.",
          ],
        ),
      if (vegetables.isNotEmpty)
        Recipe(
          title: 'Chorba de légumes',
          emoji: '🥣',
          minutes: 35,
          difficulty: RecipeDifficulty.easy,
          usedItems: vegetables,
          extraIngredients: const ['oignon', 'concentré de tomate', 'épices'],
          steps: const [
            "Fais revenir l'oignon avec le concentré de tomate.",
            'Ajoute les légumes coupés et couvre d’eau.',
            'Assaisonne et laisse mijoter 25 minutes.',
          ],
        ),
      if (smoothie.isNotEmpty)
        Recipe(
          title: 'Smoothie du frigo',
          emoji: '🥤',
          minutes: 5,
          difficulty: RecipeDifficulty.easy,
          usedItems: smoothie,
          extraIngredients: const ['miel (facultatif)'],
          steps: const [
            'Coupe les fruits en morceaux.',
            'Mixe avec le lait ou le yaourt.',
            'Sers bien frais.',
          ],
        ),
    ];

    if (recipes.isEmpty) {
      recipes.add(
        Recipe(
          title: 'Salade composée',
          emoji: '🥗',
          minutes: 10,
          difficulty: RecipeDifficulty.easy,
          usedItems: items.map((item) => item.name).take(4).toList(),
          extraIngredients: const ["huile d'olive", 'citron', 'sel'],
          steps: const [
            'Coupe tous les ingrédients en petits morceaux.',
            "Assaisonne avec l'huile, le citron et le sel.",
          ],
        ),
      );
    }

    return Result.ok(
      RecipeSuggestions(recipes: recipes.take(3).toList(), usedAi: false),
    );
  }
}