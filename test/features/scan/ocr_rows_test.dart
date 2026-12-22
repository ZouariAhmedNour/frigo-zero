import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/features/scan/data/ocr_rows.dart';

void main() {
  test('remet chaque prix en face de son article', () {
    // L'OCR a lu la colonne des noms, puis celle des prix.
    final lines = [
      const OcrLine('LAIT 1L', Rect.fromLTWH(10, 100, 120, 20)),
      const OcrLine('BEURRE 200G', Rect.fromLTWH(10, 130, 140, 20)),
      const OcrLine('2.900', Rect.fromLTWH(300, 102, 60, 20)),
      const OcrLine('6.300', Rect.fromLTWH(300, 131, 60, 20)),
    ];

    expect(rebuildRows(lines), 'LAIT 1L  2.900\nBEURRE 200G  6.300');
  });
}