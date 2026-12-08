/// What the app could read from a licence photo; either field may be missing.
class LicenceDetails {
  /// Creates the details.
  const LicenceDetails({this.number, this.expiresOn});

  /// The licence number, upper case without spaces.
  final String? number;

  /// The last day the licence is valid.
  final DateTime? expiresOn;

  /// Whether nothing was read.
  bool get isEmpty => number == null && expiresOn == null;
}

const _months = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
  'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
];

final _labelledNumber = RegExp(
  r'(?:licen[cs]e|lic|dl|reg(?:istration)?)\.?\s*(?:no|number|#)\.?\s*[:.]?\s*'
  r'([A-Z0-9][A-Z0-9/\- ]{3,30})',
  caseSensitive: false,
);

// The smart driving licence of BRTA: area, seven digits, class, serial.
final _drivingNumber = RegExp(r'\b[A-Z]{2}\d{7}[A-Z]\d{5}\b');

final _expiryLabel = RegExp(
  r'valid|expir|exp\b|till|upto|up to|মেয়াদ',
  caseSensitive: false,
);

final _wordDate = RegExp(
  r'(\d{1,2})[\s\-./]*([A-Za-z]{3})[A-Za-z]*[\s\-./,]*(\d{4})',
);
final _dayFirst = RegExp(r'\b(\d{1,2})[\-./](\d{1,2})[\-./](\d{4})\b');
final _yearFirst = RegExp(r'\b(\d{4})[\-./](\d{1,2})[\-./](\d{1,2})\b');

/// Reads the number and expiry date from the English text of a licence.
///
/// Licences differ by issuer (BRTA driving licences, city trade licences), so
/// the number is taken after a "Licence No"-style label or from the BRTA
/// pattern, and the expiry is the date on a "valid / expiry" line or, failing
/// that, the latest date printed, since issue and birth dates come earlier.
LicenceDetails parseLicenceText(String text) =>
    LicenceDetails(number: _number(text), expiresOn: _expiry(text));

String? _number(String text) {
  final driving = _drivingNumber.firstMatch(text.toUpperCase());
  if (driving != null) return driving.group(0);
  for (final line in text.split('\n')) {
    final match = _labelledNumber.firstMatch(line);
    if (match == null) continue;
    final value = match.group(1)!.replaceAll(' ', '').toUpperCase();
    if (RegExp(r'\d').hasMatch(value)) return value;
  }
  return null;
}

DateTime? _expiry(String text) {
  final lines = text.split('\n');
  for (var i = 0; i < lines.length; i++) {
    if (!_expiryLabel.hasMatch(lines[i])) continue;
    final next = i + 1 < lines.length ? lines[i + 1] : '';
    final dates = _dates(lines[i]);
    final found = dates.isNotEmpty ? dates : _dates(next);
    if (found.isNotEmpty) return found.last;
  }
  final all = _dates(text)..sort();
  return all.isEmpty ? null : all.last;
}

List<DateTime> _dates(String text) {
  final found = <(int, DateTime)>[];
  void add(Match m, int y, int mo, int d) {
    final date = _valid(y, mo, d);
    if (date != null) found.add((m.start, date));
  }

  for (final m in _wordDate.allMatches(text)) {
    final month = _months.indexOf(m.group(2)!.toLowerCase());
    if (month >= 0) add(m, _int(m, 3), month + 1, _int(m, 1));
  }
  for (final m in _dayFirst.allMatches(text)) {
    add(m, _int(m, 3), _int(m, 2), _int(m, 1));
  }
  for (final m in _yearFirst.allMatches(text)) {
    add(m, _int(m, 1), _int(m, 2), _int(m, 3));
  }
  found.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final (_, date) in found) date];
}

int _int(Match m, int group) => int.parse(m.group(group)!);

DateTime? _valid(int year, int month, int day) {
  if (month < 1 || month > 12 || day < 1) return null;
  final date = DateTime(year, month, day);
  return date.month == month ? date : null;
}
