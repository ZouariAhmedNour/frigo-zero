import '../../../core/error/result.dart';

/// Contrat de stockage d'images. L'app ne sait pas qu'il s'agit de
/// Cloudinary : on pourrait passer à Firebase Storage sans toucher au reste.
abstract interface class ImageStorage {
  /// Envoie l'image et renvoie son URL publique (https).
  /// [onProgress] reçoit l'avancement entre 0 et 1.
  Future<Result<String>> uploadImage(
    String filePath, {
    void Function(double progress)? onProgress,
  });
}