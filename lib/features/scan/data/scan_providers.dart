import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../domain/receipt_parser.dart';
import '../domain/text_recognizer_service.dart';
import 'fallback_receipt_parser.dart';
import 'gemini_receipt_parser.dart';
import 'local_receipt_parser.dart';
import 'mlkit_text_recognizer_service.dart';

final textRecognizerServiceProvider = Provider<TextRecognizerService>(
  (ref) => MlKitTextRecognizerService(),
);

final receiptModelProvider = Provider<GenerativeModel>(
  (ref) => FirebaseAI.googleAI().generativeModel(
    model: AppConfig.geminiModel,
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      responseSchema: receiptSchema,
      temperature: 0.1,
    ),
  ),
);

final receiptParserProvider = Provider<ReceiptParser>(
  (ref) => FallbackReceiptParser(
    GeminiReceiptParser(ref.watch(receiptModelProvider)),
    LocalReceiptParser(),
  ),
);