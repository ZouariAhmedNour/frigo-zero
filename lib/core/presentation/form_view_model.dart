import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';

import '../error/failure.dart';
import '../error/result.dart';
import '../utils/context_extensions.dart';

/// ViewModel de base pour les formulaires.
///
/// L'état est un `AsyncValue<void>` : `AsyncData` (au repos ou succès),
/// `AsyncLoading` (envoi en cours) ou `AsyncError` (avec une [Failure]).
abstract class FormViewModel extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Exécute [action] en gérant le chargement et l'erreur.
  /// Renvoie `true` si l'action a réussi.
  Future<bool> run(Future<Result<void>> Function() action) async {
    state = const AsyncLoading();
    final result = await action();
    if (!ref.mounted) return result.isOk;

    state = result.fold(
      ok: (_) => const AsyncData(null),
      err: (failure) => AsyncError(failure, StackTrace.current),
    );
    return result.isOk;
  }

  void emitFailure(Failure failure) =>
      state = AsyncError(failure, StackTrace.current);
}

/// Message à afficher pour n'importe quelle erreur.
String failureMessage(Object error) =>
    error is Failure ? error.message : const UnknownFailure().message;

extension FormErrorListener on WidgetRef {
  /// Affiche une SnackBar d'erreur chaque fois que [provider] passe en erreur.
  /// Les annulations volontaires ([CancelledFailure]) sont ignorées.
  void listenForErrors(
    ProviderListenable<AsyncValue<void>> provider,
    BuildContext context,
  ) {
    listen(provider, (_, state) {
      if (state case AsyncError(:final error) when error is! CancelledFailure) {
        context.showErrorSnackBar(failureMessage(error));
      }
    });
  }
}