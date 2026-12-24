import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/utils/text_normalize.dart';
import '../../food/domain/food_item.dart';
import '../domain/recipe.dart';
import '../domain/recipe_repository.dart';

final recipesSchema = Schema.object(
  properties: {
    'recipes': Schema.array(
      items: Schema.object(
        properties: {
          'title': Schema.string(),
          'emoji': Schema.string(description: 'Un seul emoji.'),
          'minutes': Schema.integer(description: 'Temps total en minutes.'),
          'difficulty': Schema.enumString(enumValues: ['facile', 'moyen']),
          'usedItems': Schema.array(
            items: Schema.string(),
            description: 'Noms EXACTS des aliments de la liste utilisés.',
          ),
          'extraIngredients': Schema.array(items: Schema.string()),
          'steps': Schema.array(items: Schema.string()),
          'tip': Schema.string(description: 'Astuce anti-gaspi courte.'),
        },
        optionalProperties: ['tip'],
      ),
    ),
  },
);

String buildRecipePrompt(List<FoodItem> items, {DateTime? now}) {
  final list = [
    for (final item in items)
      '- ${item.name} (${item.category.label}'
          '${item.quantity > 1 ? ', ×${item.quantity}' : ''}'
          ', à consommer dans ${item.daysLeft(now)} jour(s)'
          '${item.isOpened ? ', déjà ouvert' : ''})',
  ].join('\n');

  return '''
Tu es un chef anti-gaspillage. Propose 3 recettes simples et différentes pour
cuisiner en priorité ces aliments qui vont bientôt périmer :
$list

Règles :
- Utilise au maximum les aliments de la liste, en commençant par les plus urgents.
- usedItems : recopie EXACTEMENT les noms de la liste ci-dessus.
- extraIngredients : seulement des ingrédients courants (sel, huile, farine, épices…).
- Cuisine familiale, de préférence méditerranéenne ou tunisienne.
- 3 à 6 étapes courtes, en français, à l'impératif.
- minutes : temps total réaliste.
- Sécurité alimentaire : viande, volaille et poisson toujours bien cuits à cœur.
''';
}

/// Recettes générées par Gemini (Firebase AI Logic).
class GeminiRecipeRepository implements RecipeRepository {
  GeminiRecipeRepository(this._model);

  final GenerativeModel _model;

  @override
  Future<Result<RecipeSuggestions>> suggest(
    List<FoodItem> items, {
    bool forceRefresh = false,
  }) =>
      Result.guard(
        () async {
          final response = await _model
              .generateContent([Content.text(buildRecipePrompt(items))])
              .timeout(const Duration(seconds: 40));
          final json = response.text;
          if (json == null || json.isEmpty) {
            throw const FormatException('Réponse vide de Gemini.');
          }
          return recipesFromGeminiJson(
            jsonDecode(json) as Map<String, dynamic>,
            items,
          );
        },
      onError: (error) {
          debugPrint('❌ Gemini recettes : $error');
          return const UnknownFailure("Les recettes n'ont pas pu être générées.");
        },
      );
}

/// Convertit et sécurise la réponse de Gemini.
/// Les noms d'aliments sont recalés sur ceux du frigo (les autres sont ignorés).
RecipeSuggestions recipesFromGeminiJson(
  Map<String, dynamic> json,
  List<FoodItem> fridgeItems,
) {
  final namesInFridge = {
    for (final item in fridgeItems) normalizeText(item.name): item.name,
  };

  final raw = json['recipes'];
  final recipes = <Recipe>[
    if (raw is List)
      for (final recipe in raw.whereType<Map<String, dynamic>>())
        if (_text(recipe['title']) != null && _strings(recipe['steps']).isNotEmpty)
          Recipe(
            title: _limit(_text(recipe['title'])!, 80),
            emoji: _emoji(recipe['emoji']),
            minutes: ((recipe['minutes'] as num?)?.toInt() ?? 20)
                .clamp(5, 240)
                .toInt(),
            difficulty: recipe['difficulty'] == 'moyen'
                ? RecipeDifficulty.medium
                : RecipeDifficulty.easy,
           usedItems: {
              for (final name in _strings(recipe['usedItems']))
                ?namesInFridge[normalizeText(name)],
            }.toList(),
            extraIngredients: _strings(recipe['extraIngredients']).take(10).toList(),
            steps: _strings(recipe['steps'])
                .take(8)
                .map((step) => _limit(step, 300))
                .toList(),
            tip: _text(recipe['tip']) == null ? null : _limit(_text(recipe['tip'])!, 200),
          ),
  ];
  return RecipeSuggestions(recipes: recipes.take(3).toList());
}

List<String> _strings(Object? value) => value is List
    ? [
        for (final item in value)
          if (item is String && item.trim().isNotEmpty) item.trim(),
      ]
    : const [];

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

String _limit(String text, int max) =>
    text.length > max ? text.substring(0, max) : text;

String _emoji(Object? value) {
  final text = _text(value);
  return text == null || text.length > 8 ? '🍽️' : text;
}