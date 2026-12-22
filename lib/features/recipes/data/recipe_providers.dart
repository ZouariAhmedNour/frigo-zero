import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../domain/recipe_repository.dart';
import 'gemini_recipe_repository.dart';
import 'local_recipe_repository.dart';
import 'recipe_repository_decorators.dart';

final recipeModelProvider = Provider<GenerativeModel>(
  (ref) => FirebaseAI.googleAI().generativeModel(
    model: AppConfig.geminiModel,
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      responseSchema: recipesSchema,
      temperature: 0.8, // créatif : des recettes variées
    ),
  ),
);

/// Gemini → secours local, le tout derrière un cache.
/// Provider non « autoDispose » : le cache vit toute la session.
final recipeRepositoryProvider = Provider<RecipeRepository>(
  (ref) => CachedRecipeRepository(
    FallbackRecipeRepository(
      GeminiRecipeRepository(ref.watch(recipeModelProvider)),
      LocalRecipeRepository(),
    ),
  ),
);