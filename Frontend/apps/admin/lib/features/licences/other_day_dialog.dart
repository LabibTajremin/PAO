import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pao_admin/features/licences/reminder_rules.dart';
import 'package:pao_admin/shared/form_dialog.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Asks for a reminder day the chips do not offer; resolves with it, or null.
Future<int?> showOtherDayDialog(BuildContext context) => showPaoDialog<int>(
  context: context,
  builder: (_) => const _OtherDayDialog(),
);

class _OtherDayDialog extends StatefulWidget {
  const _OtherDayDialog();

  @override
  State<_OtherDayDialog> createState() => _OtherDayDialogState();
}

class _OtherDayDialogState extends State<_OtherDayDialog> {
  final _day = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _day.dispose();
    super.dispose();
  }

  void _add() {
    final day = int.tryParse(_day.text.trim());
    if (day == null || day < 1 || day > maxReminderDay) {
      return setState(() => _error = context.t.licenceReminderOtherHint);
    }
    Navigator.pop(context, day);
  }

  @override
  Widget build(BuildContext context) => FormDialog(
    title: context.t.licenceReminderOther,
    saveLabel: context.t.licenceReminderAdd,
    onSave: _add,
    width: 360,
    children: [
      PaoTextField(
        label: context.t.licenceReminderOtherHint,
        controller: _day,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      ),
      if (_error != null) FormError(_error!),
    ],
  );
}
