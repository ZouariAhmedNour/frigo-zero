import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../data/profile_providers.dart';

final editNameViewModelProvider =
    NotifierProvider.autoDispose<EditNameViewModel, AsyncValue<void>>(
  EditNameViewModel.new,
);

class EditNameViewModel extends FormViewModel {
  Future<bool> save(String displayName) => run(
        () => ref.read(profileRepositoryProvider).updateDisplayName(displayName),
      );
}