import '../../../core/error/result.dart';

/// Contrat de modification du profil de l'utilisateur connecté.
abstract interface class ProfileRepository {
  Future<Result<void>> updateDisplayName(String displayName);

  /// Envoie la photo, puis l'enregistre comme photo de profil.
  Future<Result<void>> updatePhoto(
    String localFilePath, {
    void Function(double progress)? onProgress,
  });
}