import '../../../core/error/result.dart';
import '../domain/receipt_parser.dart';
import '../domain/scanned_item.dart';

/// Essaie l'analyse principale (Gemini), puis l'analyse de secours (locale).
class FallbackReceiptParser implements ReceiptParser {
  FallbackReceiptParser(this._primary, this._fallback);

  final ReceiptParser _primary;
  final ReceiptParser _fallback;

  @override
  Future<Result<ReceiptScanResult>> parse(String receiptText) async {
    final result = await _primary.parse(receiptText);
    if (result.isOk) return result;
    return _fallback.parse(receiptText);
  }
}