import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../data/auth_providers.dart';

final registerViewModelProvider =
    NotifierProvider.autoDispose<RegisterViewModel, AsyncValue<void>>(
  RegisterViewModel.new,
);

class RegisterViewModel extends FormViewModel {
  Future<bool> signUp({
    required String displayName,
    required String email,
    required String password,
  }) =>
      run(
        () => ref.read(authRepositoryProvider).signUp(
              displayName: displayName,
              email: email,
              password: password,
            ),
      );
}