/// The setting with the days before a licence ends when partners are reminded.
const reminderDaysKey = 'verification.licence_reminder_days';

/// The setting with the days between notices once a licence has ended.
const reminderRepeatKey = 'verification.licence_expired_repeat_days';

/// The days offered as chips; the admin can add any other day.
const reminderPresets = [90, 60, 30, 15, 7, 3, 1];

/// The most days the server accepts.
const maxReminderDays = 8;

/// The furthest ahead a reminder may go.
const maxReminderDay = 365;

/// The longest gap between notices after the end.
const maxRepeatDays = 90;

/// The days in a stored value such as `30,7,1`, largest first; parts that are
/// not a day from 1 to 365 are left out.
List<int> parseReminderDays(String value) => {
  for (final part in value.split(','))
    if (int.tryParse(part.trim()) case final d?
        when d >= 1 && d <= maxReminderDay)
      d,
}.toList()..sort((a, b) => b.compareTo(a));

/// [days] as the server stores them, largest first.
String formatReminderDays(Iterable<int> days) =>
    (days.toList()..sort((a, b) => b.compareTo(a))).join(',');

/// The chips to show: the presets and any other day already picked.
List<int> reminderChoices(Iterable<int> picked) =>
    ({...reminderPresets, ...picked}.toList()..sort((a, b) => b.compareTo(a)));

/// The repeat gap typed in [text], or null unless 1 to 90.
int? parseRepeatDays(String text) => switch (int.tryParse(text.trim())) {
  final d? when d >= 1 && d <= maxRepeatDays => d,
  _ => null,
};
