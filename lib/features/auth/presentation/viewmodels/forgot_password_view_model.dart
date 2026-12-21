import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../data/auth_providers.dart';

final forgotPasswordViewModelProvider =
    NotifierProvider.autoDispose<ForgotPasswordViewModel, AsyncValue<void>>(
  ForgotPasswordViewModel.new,
);

class ForgotPasswordViewModel extends FormViewModel {
  Future<bool> sendResetLink(String email) =>
      run(() => ref.read(authRepositoryProvider).sendPasswordResetEmail(email));
}