import '../../../core/error/result.dart';
import 'scanned_item.dart';

/// Transforme le texte brut d'un ticket en articles structurés.
abstract interface class ReceiptParser {
  Future<Result<ReceiptScanResult>> parse(String receiptText);
}