import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../data/auth_providers.dart';

final googleSignInViewModelProvider =
    NotifierProvider.autoDispose<GoogleSignInViewModel, AsyncValue<void>>(
  GoogleSignInViewModel.new,
);

class GoogleSignInViewModel extends FormViewModel {
  /// La navigation est gérée par le router dès que la session change.
  Future<bool> signIn() =>
      run(() => ref.read(authRepositoryProvider).signInWithGoogle());
}