import 'package:intl/intl.dart';

/// The short name of weekday [day] (0 is Sunday) in [lang].
String dayLabel(int day, String lang) =>
    // 2026-12-06 is a Sunday; any known Sunday works.
    DateFormat.E(lang == 'bn' ? 'bn' : 'en')
        .format(DateTime(2026, 12, 6 + day));
