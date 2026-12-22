enum RecipeDifficulty {
  easy('Facile'),
  medium('Moyen');

  const RecipeDifficulty(this.label);

  final String label;
}

/// Une recette proposée pour cuisiner les aliments urgents.
class Recipe {
  const Recipe({
    required this.title,
    required this.emoji,
    required this.minutes,
    required this.difficulty,
    required this.usedItems,
    required this.extraIngredients,
    required this.steps,
    this.tip,
  });

  final String title;
  final String emoji;
  final int minutes;
  final RecipeDifficulty difficulty;

  /// Noms des aliments DU FRIGO utilisés par la recette.
  final List<String> usedItems;

  /// Ingrédients de base à ajouter (sel, huile…).
  final List<String> extraIngredients;
  final List<String> steps;
  final String? tip;
}

/// Résultat d'une demande de recettes.
class RecipeSuggestions {
  const RecipeSuggestions({required this.recipes, this.usedAi = true});

  static const empty = RecipeSuggestions(recipes: []);

  final List<Recipe> recipes;

  /// `false` si les recettes de secours (sans IA) ont été utilisées.
  final bool usedAi;
}