import 'dart:ui';

/// Une ligne de texte reconnue par l'OCR, avec sa position dans l'image.
class OcrLine {
  const OcrLine(this.text, this.box);

  final String text;
  final Rect box;
}

/// Reconstruit les lignes du ticket à partir des positions.
///
/// L'OCR lit souvent un ticket par colonnes (tous les noms, puis tous les
/// prix). On regroupe les morceaux qui sont à la même hauteur, puis on les
/// lit de gauche à droite : « LAIT 1L … 2.900 » redevient une seule ligne.
String rebuildRows(List<OcrLine> lines) {
  final sorted = [...lines]
    ..sort((a, b) => a.box.center.dy.compareTo(b.box.center.dy));

  final rows = <List<OcrLine>>[];
  for (final line in sorted) {
    final current = rows.isEmpty ? null : rows.last;
    final sameRow = current != null &&
        (line.box.center.dy - current.first.box.center.dy).abs() <
            line.box.height * 0.6;
    if (sameRow) {
      current.add(line);
    } else {
      rows.add([line]);
    }
  }

  return rows.map((row) {
    row.sort((a, b) => a.box.left.compareTo(b.box.left));
    return row.map((line) => line.text).join('  ');
  }).join('\n');
}