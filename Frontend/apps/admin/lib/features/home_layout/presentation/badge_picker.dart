import 'package:flutter/material.dart';
import 'package:pao_admin/features/catalog/presentation/localized_fields.dart';
import 'package:pao_admin/shared/form_checks.dart';
import 'package:pao_admin/shared/form_dialog.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// Longest badge text that fits a small tile (ADR-0046).
const _badgeMax = 24;

/// Picks a tile's badge: none, one of the app's translated ones, or the
/// admin's own words in both languages.
class BadgePicker extends StatelessWidget {
  /// Creates the picker.
  const BadgePicker({required this.badge, required this.onChanged, super.key});

  /// The current badge.
  final HomeBadge? badge;

  /// Called with the new badge, null for none.
  final ValueChanged<HomeBadge?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButton<HomeBadgeKindEnum?>(
    value: badge?.kind,
    underline: const SizedBox.shrink(),
    items: [
      DropdownMenuItem(child: Text(context.t.homeLayoutBadgeNone)),
      for (final kind in HomeBadgeKindEnum.values)
        DropdownMenuItem(
          value: kind,
          child: Text(
            kind == HomeBadgeKindEnum.custom
                ? context.t.homeLayoutBadgeCustom
                : paoBadgeLabel(context, kind.value),
          ),
        ),
    ],
    onChanged: (kind) => _pick(context, kind),
  );

  Future<void> _pick(BuildContext context, HomeBadgeKindEnum? kind) async {
    if (kind != HomeBadgeKindEnum.custom) {
      return onChanged(kind == null ? null : HomeBadge(kind: kind));
    }
    final text = await showPaoDialog<LocalizedText>(
      context: context,
      builder: (_) => _TextDialog(LocalizedInput(badge?.text)),
    );
    if (text != null) onChanged(HomeBadge(kind: kind!, text: text));
  }
}

class _TextDialog extends StatefulWidget {
  const _TextDialog(this.input);

  final LocalizedInput input;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final _errors = FormErrors();

  @override
  void dispose() {
    widget.input.dispose();
    super.dispose();
  }

  void _save() {
    final input = widget.input;
    _errors
      ..set(input.en, checkText(context.t, input.en.text, max: _badgeMax))
      ..set(input.bn, checkText(context.t, input.bn.text, max: _badgeMax));
    if (!_errors.isEmpty) return setState(() {});
    Navigator.pop(context, input.value);
  }

  @override
  Widget build(BuildContext context) => FormDialog(
    title: context.t.homeLayoutCustomTitle,
    onSave: _save,
    children: [
      LocalizedFields(
        input: widget.input,
        label: context.t.homeLayoutCustomTitle,
        errors: _errors,
      ),
    ],
  );
}
