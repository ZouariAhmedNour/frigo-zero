import 'package:dio/dio.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../domain/image_storage.dart';

/// Envoi d'images vers Cloudinary avec un preset « unsigned ».
class CloudinaryImageStorage implements ImageStorage {
  CloudinaryImageStorage(
    this._dio, {
    required this.cloudName,
    required this.uploadPreset,
  });

  final Dio _dio;
  final String cloudName;
  final String uploadPreset;

  @override
  Future<Result<String>> uploadImage(
    String filePath, {
    void Function(double progress)? onProgress,
  }) =>
      Result.guard(
        () async {
          final formData = FormData.fromMap({
            'upload_preset': uploadPreset,
            'file': await MultipartFile.fromFile(filePath),
          });

          final response = await _dio.post<Map<String, dynamic>>(
            'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
            data: formData,
            onSendProgress: (sent, total) {
              if (total > 0) onProgress?.call(sent / total);
            },
          );

          final url = response.data?['secure_url'];
          if (url is! String) {
            throw const FormatException('Réponse Cloudinary sans URL.');
          }
          return url;
        },
        onError: mapUploadError,
      );
}

/// Traduit une erreur d'envoi en message compréhensible.
Failure mapUploadError(Object error) {
  if (error is! DioException) return const UnknownFailure();

  return switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout =>
      const NetworkFailure(),
    DioExceptionType.badResponse => UnknownFailure(
        'Photo refusée : ${_cloudinaryMessage(error) ?? 'format ou taille non autorisés'}.',
      ),
    _ => const UnknownFailure("L'envoi de la photo a échoué. Réessaie."),
  };
}

/// Cloudinary renvoie ses erreurs sous la forme `{"error": {"message": "..."}}`.
String? _cloudinaryMessage(DioException error) {
  final data = error.response?.data;
  if (data is Map && data['error'] is Map) {
    return (data['error'] as Map)['message'] as String?;
  }
  return null;
}