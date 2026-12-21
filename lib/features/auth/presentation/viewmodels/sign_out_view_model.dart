import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/presentation/form_view_model.dart';
import '../../data/auth_providers.dart';

final signOutViewModelProvider =
    NotifierProvider.autoDispose<SignOutViewModel, AsyncValue<void>>(
  SignOutViewModel.new,
);

class SignOutViewModel extends FormViewModel {
  Future<bool> signOut() => run(
        () => Result.guard(
          ref.read(authRepositoryProvider).signOut,
          onError: (_) => const UnknownFailure(),
        ),
      );
}