import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pao_admin/features/licences/other_day_dialog.dart';
import 'package:pao_admin/features/licences/reminder_rules.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// Saves the picked days and the repeat gap; returns why not.
typedef SaveReminders = Future<AppFailure?> Function(
  List<int> days,
  int repeat,
);

/// The renewal reminders card on A12: the admin picks the days before a
/// licence ends when partners hear about it, and the gap between notices
/// once it has ended (ADR-0050).
class ReminderCard extends StatefulWidget {
  /// Creates the card from the stored values.
  const ReminderCard({
    required this.days,
    required this.repeat,
    required this.onSave,
    required this.canEdit,
    super.key,
  });

  /// The stored days, largest first.
  final List<int> days;

  /// The stored gap after the end.
  final int repeat;

  /// Saves both values.
  final SaveReminders onSave;

  /// The admin holds `settings:manage`.
  final bool canEdit;

  @override
  State<ReminderCard> createState() => _ReminderCardState();
}

class _ReminderCardState extends State<ReminderCard> {
  late final Set<int> _days = {...widget.days};
  late final _repeat = TextEditingController(text: '${widget.repeat}');
  String? _error;
  var _saving = false;

  @override
  void dispose() {
    _repeat.dispose();
    super.dispose();
  }

  void _toggle(int day) => setState(() {
    _error = null;
    if (!_days.remove(day)) _days.add(day);
  });

  Future<void> _other() async {
    final day = await showOtherDayDialog(context);
    if (day != null) setState(() => _days.add(day));
  }

  Future<void> _save() async {
    final t = context.t;
    final repeat = parseRepeatDays(_repeat.text);
    final error = _days.isEmpty
        ? t.licenceRemindersNone
        : _days.length > maxReminderDays
        ? t.licenceRemindersTooMany
        : repeat == null
        ? t.licenceRepeatInvalid
        : null;
    setState(() => _error = error);
    if (error != null) return;
    setState(() => _saving = true);
    final failure = await widget.onSave(
      parseReminderDays(formatReminderDays(_days)),
      repeat!,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = context.failureText(failure);
    });
    if (failure == null) showDone(context, t.formSaved);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = Theme.of(context).textTheme;
    final picked = parseReminderDays(formatReminderDays(_days));
    return PaoCard(
      child: ListenableBuilder(
        listenable: _repeat,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: PaoSpace.lg,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: PaoSpace.xs,
              children: [
                Text(t.licenceRemindersTitle, style: text.titleMedium),
                Text(t.licenceRemindersBody, style: text.bodyMedium),
              ],
            ),
            Wrap(
              spacing: PaoSpace.sm,
              runSpacing: PaoSpace.sm,
              children: [
                for (final day in reminderChoices(_days))
                  FilterChip(
                    label: Text(t.licenceReminderDay(day)),
                    selected: _days.contains(day),
                    onSelected: widget.canEdit ? (_) => _toggle(day) : null,
                  ),
                if (widget.canEdit)
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 18),
                    label: Text(t.licenceReminderOther),
                    onPressed: _other,
                  ),
              ],
            ),
            Wrap(
              spacing: PaoSpace.md,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(t.licenceRepeatBefore),
                SizedBox(
                  width: 72,
                  child: TextField(
                    key: const ValueKey('repeat-days'),
                    controller: _repeat,
                    enabled: widget.canEdit,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                Text(t.licenceRepeatAfter),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    picked.isEmpty
                        ? t.licenceRemindersNone
                        : t.licenceRemindersSummary(
                            picked.join(', '),
                            _repeat.text.trim(),
                          ),
                    style: text.bodySmall,
                  ),
                ),
                if (widget.canEdit)
                  PaoButton(
                    label: context.common.actionSave,
                    expand: false,
                    loading: _saving,
                    onPressed: _save,
                  ),
              ],
            ),
            if (_error case final error?)
              Text(error, style: TextStyle(color: context.pao.dangerInk)),
          ],
        ),
      ),
    );
  }
}
