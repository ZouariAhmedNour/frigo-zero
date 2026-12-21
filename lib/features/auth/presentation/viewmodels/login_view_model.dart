import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../data/auth_providers.dart';

final loginViewModelProvider =
    NotifierProvider.autoDispose<LoginViewModel, AsyncValue<void>>(
  LoginViewModel.new,
);

class LoginViewModel extends FormViewModel {
  Future<bool> signIn({required String email, required String password}) =>
      run(
        () => ref
            .read(authRepositoryProvider)
            .signIn(email: email, password: password),
      );

  /// Après une connexion réussie : l'email est-il vérifié ?
  bool get isEmailVerified =>
      ref.read(authRepositoryProvider).currentUser?.emailVerified ?? false;
}