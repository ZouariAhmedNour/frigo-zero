import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../domain/text_recognizer_service.dart';
import 'ocr_rows.dart';

/// OCR avec Google ML Kit, exécuté sur le téléphone (hors ligne).
class MlKitTextRecognizerService implements TextRecognizerService {
  @override
  Future<Result<String>> recognize(String imagePath) => Result.guard(
        () async {
          final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
          try {
            final recognized = await recognizer.processImage(
              InputImage.fromFilePath(imagePath),
            );
            final text = rebuildRows([
              for (final block in recognized.blocks)
                for (final line in block.lines)
                  OcrLine(line.text, line.boundingBox),
            ]);
            if (text.trim().isEmpty) {
              throw const ValidationFailure(
                'Aucun texte détecté. Reprends la photo bien à plat et éclairée.',
              );
            }
            return text;
          } finally {
            await recognizer.close();
          }
        },
        onError: (error) => error is Failure
            ? error
            : const UnknownFailure(
                'Impossible de lire le ticket. Reprends la photo.',
              ),
      );
}