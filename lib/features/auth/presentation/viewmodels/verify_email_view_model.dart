import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/presentation/form_view_model.dart';
import '../../data/auth_providers.dart';

final verifyEmailViewModelProvider =
    NotifierProvider.autoDispose<VerifyEmailViewModel, AsyncValue<void>>(
  VerifyEmailViewModel.new,
);

class VerifyEmailViewModel extends FormViewModel {
  String get email => ref.read(authRepositoryProvider).currentUser?.email ?? '';

  Future<bool> resendEmail() =>
      run(() => ref.read(authRepositoryProvider).sendEmailVerification());

  /// Vérifie auprès du serveur si l'utilisateur a cliqué sur le lien.
  Future<bool> checkVerified() async {
    state = const AsyncLoading();
    final result =
        await ref.read(authRepositoryProvider).reloadAndCheckEmailVerified();
    if (!ref.mounted) return false;

    return result.fold(
      ok: (verified) {
        if (verified) {
          state = const AsyncData(null);
        } else {
          emitFailure(
            const AuthFailure(
              "Ton email n'est pas encore vérifié. Clique sur le lien reçu.",
            ),
          );
        }
        return verified;
      },
      err: (failure) {
        emitFailure(failure);
        return false;
      },
    );
  }

  Future<void> signOut() => ref.read(authRepositoryProvider).signOut();
}