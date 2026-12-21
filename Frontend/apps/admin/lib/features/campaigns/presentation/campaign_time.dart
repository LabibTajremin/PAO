import 'package:flutter/material.dart';

/// Picks a future date and time; null when the admin cancels either step.
typedef PickTime = Future<DateTime?> Function(BuildContext context);

/// Asks for a date, then a time, from today to a year ahead.
Future<DateTime?> pickSendTime(BuildContext context) async {
  final now = DateTime.now();
  final day = await showDatePicker(
    context: context,
    initialDate: now,
    firstDate: now,
    lastDate: now.add(const Duration(days: 365)),
  );
  if (day == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(now),
  );
  return time == null
      ? null
      : DateTime(day.year, day.month, day.day, time.hour, time.minute);
}
