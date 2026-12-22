import 'dart:math' as math;

import '../../../core/utils/text_normalize.dart';

/// Une date trouvée sur l'emballage, avec son score de confiance.
class ExpiryCandidate {
  const ExpiryCandidate(this.date, this.score);

  final DateTime date;
  final int score;
}

/// Trouve la date de péremption dans le texte lu sur un emballage.
///
/// Un emballage contient souvent plusieurs dates (fabrication, lot…) et
/// des nombres (prix, poids). Chaque date trouvée reçoit un score selon
/// le mot-clé qui la précède, son format et sa vraisemblance.
class ExpiryDateParser {
  const ExpiryDateParser();

  /// 31/12/2026, 31.12.26, 31-12-2026, 31 12 26
  static final _fullDate = RegExp(
    r'(?<!\d)(\d{1,2})\s?[/.\- ]\s?(\d{1,2})\s?[/.\- ]\s?(\d{4}|\d{2})(?!\d)',
  );

  /// 31 dec 2026, 31 decembre 26, 5 janv. 2027
  static final _textMonth = RegExp(
    r'(?<!\d)(\d{1,2})\s*(janv?|fevr?|feb|mars?|avr|apr|mai|may|juin|jun|juil|jul|aout|aou|aug|sept?|oct|nov|dec)[a-z]*\.?\s*(\d{4}|\d{2})?(?!\d)',
  );

  /// 12/2027 (mois/année : fin du mois)
  static final _monthYear = RegExp(r'(?<![\d/.\-])(\d{1,2})[/.\-](\d{4})(?![\d/.\-])');

  /// 31/12 (sans année)
  static final _dayMonth = RegExp(r'(?<![\d/.\-])(\d{1,2})[/.\-](\d{1,2})(?![\d/.\-])');

  static const _monthNumbers = {
    'jan': 1, 'fev': 2, 'feb': 2, 'mar': 3, 'avr': 4, 'apr': 4, 'mai': 5,
    'may': 5, 'jui': 0, 'jun': 6, 'jul': 7, 'aou': 8, 'aug': 8, 'sep': 9,
    'oct': 10, 'nov': 11, 'dec': 12,
  };

  /// Mots qui annoncent la date de péremption.
  static const _expiryWords = [
    'consommer', 'dlc', 'ddm', 'exp', 'best before', 'use by', 'bb',
    'avant', 'jusqu', 'peremption',
  ];

  /// Mots qui annoncent une AUTRE date (fabrication, lot…).
  static const _productionWords = [
    'fab', 'prod', 'emb', 'lot', 'conditionne', 'packed', 'mfg',
  ];

  /// Renvoie les dates trouvées, de la plus probable à la moins probable.
  List<ExpiryCandidate> parse(String text, {DateTime? now}) {
    final clock = now ?? DateTime.now();
    final today = DateTime(clock.year, clock.month, clock.day);
    final best = <DateTime, int>{};

    void add(DateTime? date, int score) {
      if (date == null || !_isPlausible(date, today)) return;
      final adjusted = score + (date.isBefore(today) ? -20 : 10);
      best[date] = math.max(best[date] ?? -999, adjusted);
    }

    final lines = text.split('\n').map(normalizeText).toList();
    for (var i = 0; i < lines.length; i++) {
      // On garde la ligne précédente : « A consommer jusqu'au » est
      // souvent sur la ligne au-dessus de la date.
      final previous = i > 0 ? '${lines[i - 1]} ' : '';
      final line = lines[i];

      int context(int start) =>
          _keywordScore(previous + line.substring(0, start));

      for (final m in _fullDate.allMatches(line)) {
        add(
          _date(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!)),
          30 + context(m.start),
        );
      }
      for (final m in _textMonth.allMatches(line)) {
        final month = _monthFromWord(m[2]!);
        final year = m[3] == null ? null : int.parse(m[3]!);
        add(
          year == null
              ? _withoutYear(month, int.parse(m[1]!), today)
              : _date(year, month, int.parse(m[1]!)),
          (year == null ? 15 : 30) + context(m.start),
        );
      }
      for (final m in _monthYear.allMatches(line)) {
        final month = int.parse(m[1]!);
        // 12/2027 → 31/12/2027 (le jour 0 du mois suivant = dernier jour).
        add(
          _date(int.parse(m[2]!), month + 1, 0, checkDay: false),
          20 + context(m.start),
        );
      }
      for (final m in _dayMonth.allMatches(line)) {
        add(
          _withoutYear(int.parse(m[2]!), int.parse(m[1]!), today),
          10 + context(m.start),
        );
      }
    }

    final candidates = [
      for (final entry in best.entries) ExpiryCandidate(entry.key, entry.value),
    ]..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        return byScore != 0 ? byScore : a.date.compareTo(b.date);
      });
    return candidates;
  }

  /// +50 si le mot-clé le plus proche annonce la péremption,
  /// −40 s'il annonce une date de fabrication ou un lot.
  static int _keywordScore(String before) {
    final window =
        before.length > 40 ? before.substring(before.length - 40) : before;
    final expiry = _lastIndexOfAny(window, _expiryWords);
    final production = _lastIndexOfAny(window, _productionWords);
    if (expiry < 0 && production < 0) return 0;
    return expiry > production ? 50 : -40;
  }

  static int _lastIndexOfAny(String text, List<String> words) =>
      words.map(text.lastIndexOf).fold(-1, math.max);

  static int _monthFromWord(String word) {
    if (word.startsWith('juin') || word == 'jun') return 6;
    if (word.startsWith('juil') || word == 'jul') return 7;
    return _monthNumbers[word.substring(0, 3)] ?? 0;
  }

  /// Construit une date valide, ou `null` (ex. 31/02 ou mois 13).
  static DateTime? _date(int year, int month, int day, {bool checkDay = true}) {
    final fullYear = year < 100 ? 2000 + year : year;
    if (month < 1 || month > 13) return null;
    final date = DateTime(fullYear, month, day);
    if (checkDay && (date.month != month || date.day != day)) return null;
    return date;
  }

  /// Date sans année : cette année, ou l'année prochaine si déjà passée.
  static DateTime? _withoutYear(int month, int day, DateTime today) {
    final thisYear = _date(today.year, month, day);
    if (thisYear == null) return null;
    return thisYear.isBefore(today.subtract(const Duration(days: 30)))
        ? _date(today.year + 1, month, day)
        : thisYear;
  }

  /// Une date de péremption crédible : pas trop ancienne, pas trop lointaine.
  static bool _isPlausible(DateTime date, DateTime today) =>
      date.isAfter(today.subtract(const Duration(days: 60))) &&
      date.isBefore(DateTime(today.year + 6, today.month, today.day));
}