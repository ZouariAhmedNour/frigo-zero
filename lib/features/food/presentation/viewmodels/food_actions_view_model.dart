import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/result.dart';
import '../../../../core/presentation/form_view_model.dart';
import '../../data/food_providers.dart';
import '../../domain/food_item.dart';

final foodActionsViewModelProvider =
    NotifierProvider.autoDispose<FoodActionsViewModel, AsyncValue<void>>(
  FoodActionsViewModel.new,
);

/// Actions d'écriture sur les aliments (ajout, modification, suppression).
/// La lecture passe par [foodItemsProvider], déjà en temps réel.
class FoodActionsViewModel extends FormViewModel {
  /// Ajoute l'aliment s'il est nouveau, sinon le modifie.
  Future<bool> save(FoodItem item) => run(() async {
        final repository = ref.read(foodRepositoryProvider);
        if (!item.isNew) return repository.updateItem(item);

        final result = await repository.addItem(item);
        return result.fold(
          ok: (_) => const Result<void>.ok(null),
          err: (failure) => Result<void>.err(failure),
        );
      });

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