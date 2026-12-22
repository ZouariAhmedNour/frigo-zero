import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../data/profile_providers.dart';

/// Avancement de l'envoi de la photo : `null` si aucun envoi, sinon 0 → 1.
final avatarUploadProgressProvider =
    NotifierProvider.autoDispose<UploadProgressNotifier, double?>(
  UploadProgressNotifier.new,
);

class UploadProgressNotifier extends Notifier<double?> {
  @override
  double? build() => null;

  void report(double? progress) => state = progress;
}

final avatarViewModelProvider =
    NotifierProvider.autoDispose<AvatarViewModel, AsyncValue<void>>(
  AvatarViewModel.new,
);

class AvatarViewModel extends FormViewModel {
  Future<bool> upload(String filePath) async {
    final progress = ref.read(avatarUploadProgressProvider.notifier);
    progress.report(0);

    final success = await run(
      () => ref.read(profileRepositoryProvider).updatePhoto(
            filePath,
            onProgress: progress.report,
          ),
    );

    if (ref.mounted) progress.report(null);
    return success;
  }
}