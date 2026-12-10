/// What the app could read from an NID card; any field may be missing.
class NidDetails {
  /// Creates the details.
  const NidDetails({this.name, this.dateOfBirth, this.number, this.address});

  /// The English name, in title case.
  final String? name;

  /// The date of birth.
  final DateTime? dateOfBirth;

  /// The 10, 13 or 17 digit NID number.
  final String? number;

  /// The address printed on the back, in Bangla, its lines joined by commas.
  final String? address;

  /// Whether nothing was read.
  bool get isEmpty =>
      name == null && dateOfBirth == null && number == null && address == null;

  /// These details with [address] added.
  NidDetails withAddress(String? address) => NidDetails(
    name: name,
    dateOfBirth: dateOfBirth,
    number: number,
    address: address,
  );
}

/// The label in front of the address on the card's back.
const _addressLabel = 'ঠিকানা';

/// Reads the address from the Bangla text of an NID card's back: everything
/// after the "ঠিকানা" label, since the card prints nothing below it.
String? parseNidAddress(String text) {
  final at = text.indexOf(_addressLabel);
  if (at < 0) return null;
  final address = text
      .substring(at + _addressLabel.length)
      .replaceFirst(RegExp(r'^\s*[:ঃ]'), '')
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .join(', ');
  return address.isEmpty ? null : address;
}

const _months = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
  'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
];

final _nameLine = RegExp(r'^\s*name\s*[:.]?\s*(.*)$', caseSensitive: false);
final _date = RegExp(r'(\d{1,2})\s*([A-Za-z]{3})[A-Za-z]*\s*(\d{4})');
final _labelledNumber = RegExp(
  r'(?:nid|id)\s*no\.?\s*[:.]?\s*([\d ]{10,22})',
  caseSensitive: false,
);
final _digitRun = RegExp(r'\d[\d ]{8,21}\d');

/// Reads the name, date of birth and number from an NID card's text.
///
/// Both the old laminated card and the smart card print these in English under
/// fixed labels; the number is sometimes split into groups by spaces.
NidDetails parseNidText(String text) {
  final lines = text.split('\n').map((l) => l.trim()).toList();
  return NidDetails(
    name: _name(lines),
    dateOfBirth: _birth(text),
    number: _number(text),
  );
}

String? _name(List<String> lines) {
  for (var i = 0; i < lines.length; i++) {
    final match = _nameLine.firstMatch(lines[i]);
    if (match == null) continue;
    final inline = match.group(1)!.trim();
    final value = inline.isNotEmpty || i + 1 == lines.length
        ? inline
        : lines[i + 1];
    if (value.isNotEmpty) return _titleCase(value);
  }
  return null;
}

String _titleCase(String value) => value
    .split(RegExp(r'\s+'))
    .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
    .join(' ');

DateTime? _birth(String text) {
  for (final match in _date.allMatches(text)) {
    final month = _months.indexOf(match.group(2)!.toLowerCase());
    if (month < 0) continue;
    return DateTime(
      int.parse(match.group(3)!),
      month + 1,
      int.parse(match.group(1)!),
    );
  }
  return null;
}

String? _number(String text) {
  final labelled = _labelledNumber.firstMatch(text);
  final candidates = [
    if (labelled != null) labelled.group(1)!,
    ..._digitRun.allMatches(text).map((m) => m.group(0)!),
  ];
  for (final candidate in candidates) {
    final digits = candidate.replaceAll(' ', '');
    if (const [10, 13, 17].contains(digits.length)) return digits;
  }
  return null;
}
