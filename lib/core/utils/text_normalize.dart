const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u',
  'ç': 'c', 'œ': 'oe', 'æ': 'ae',
};

/// Minuscules et sans accents : « ÉCRÉMÉ » → « ecreme ».
String normalizeText(String text) {
  final buffer = StringBuffer();
  for (final char in text.toLowerCase().split('')) {
    buffer.write(_accents[char] ?? char);
  }
  return buffer.toString();
}

/// Découpe un texte normalisé en mots (lettres uniquement).
List<String> wordsOf(String text) => normalizeText(text)
    .split(RegExp('[^a-z]+'))
    .where((word) => word.isNotEmpty)
    .toList();