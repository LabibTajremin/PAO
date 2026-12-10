import 'package:intl/intl.dart';

/// The short name of weekday [day] (0 is Sunday) in [lang].
String dayLabel(int day, String lang) =>
    // 2026-12-06 is a Sunday; any known Sunday works.
    DateFormat.E(lang == 'bn' ? 'bn' : 'en')
        .format(DateTime(2026, 12, 6 + day));

/// [days] in week order, e.g. "Sun, Mon, Fri"; [every] when all seven.
String daysLabel(List<int> days, String lang, String every) {
  if (days.toSet().length == 7) return every;
  return [
    for (final d in [...days]..sort()) dayLabel(d, lang),
  ].join(', ');
}
