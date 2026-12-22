/// Formate une date au format français `31/12/2026`.
String formatDate(DateTime date) =>
    '${_twoDigits(date.day)}/${_twoDigits(date.month)}/${date.year}';

String _twoDigits(int value) => value.toString().padLeft(2, '0');