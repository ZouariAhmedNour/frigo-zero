import '../../../core/error/result.dart';

/// Lit le texte d'une image (OCR).
abstract interface class TextRecognizerService {
  Future<Result<String>> recognize(String imagePath);
}