import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/result.dart';
import '../../../../core/presentation/form_view_model.dart';
import '../../data/food_providers.dart';
import '../../data/shelf_life_providers.dart';
import '../../domain/food_item.dart';
import '../../domain/shelf_life.dart';

final foodActionsViewModelProvider =
    NotifierProvider.autoDispose<FoodActionsViewModel, AsyncValue<void>>(
  FoodActionsViewModel.new,
);

/// Actions d'écriture sur les aliments (ajout, modification, suppression).
/// La lecture passe par [foodItemsProvider], déjà en temps réel.
class FoodActionsViewModel extends FormViewModel {
  /// Ajoute l'aliment s'il est nouveau, sinon le modifie.
  /// [previous] : la version avant modification (pour l'apprentissage).
  Future<bool> save(FoodItem item, {FoodItem? previous}) => run(() async {
        final repository = ref.read(foodRepositoryProvider);
        final Result<void> result;
        if (item.isNew) {
          final added = await repository.addItem(item);
          result = added.fold(
            ok: (_) => const Result<void>.ok(null),
            err: (failure) => Result<void>.err(failure),
          );
        } else {
          result = await repository.updateItem(item);
        }

        if (result.isOk) await _learnFrom(item, previous);
        return result;
      });

  /// Une vraie date (saisie ou scannée) améliore les prochaines estimations.
  /// Apprentissage « au mieux » : un échec ici ne bloque pas l'enregistrement.
  Future<void> _learnFrom(FoodItem item, FoodItem? previous) async {
    if (!shouldLearnFrom(item, previous: previous)) return;
    final observed = observedShelfLifeDays(item)!;
    final updated =
        ref.read(shelfLifeEstimatorProvider).current(item.category).learn(observed);
    await ref.read(shelfLifeRepositoryProvider).save(item.category, updated);
  }

  Future<bool> delete(String id) =>
      run(() => ref.read(foodRepositoryProvider).deleteItem(id));

  /// Annule une suppression en recréant l'aliment avec le même identifiant.
  Future<bool> restore(FoodItem item) =>
      run(() => ref.read(foodRepositoryProvider).updateItem(item));

  /// Marque l'aliment comme ouvert, ou annule l'ouverture.
  Future<bool> toggleOpened(FoodItem item) => run(
        () => ref.read(foodRepositoryProvider).updateItem(
              item.isOpened
                  ? item.copyWith(clearOpenedAt: true)
                  : item.copyWith(openedAt: DateTime.now()),
            ),
      );
}