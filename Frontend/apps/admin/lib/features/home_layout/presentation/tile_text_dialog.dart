import 'package:flutter/material.dart';
import 'package:pao_admin/features/catalog/presentation/localized_fields.dart';
import 'package:pao_admin/shared/form_checks.dart';
import 'package:pao_admin/shared/form_dialog.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// Longest title and line that fit a large tile; the API holds the same.
const _titleMax = 40;
const _subtitleMax = 60;

/// A tile's own title and the line under it, both optional.
typedef TileText = ({LocalizedText? title, LocalizedText? subtitle});

/// Opens the dialog that writes a tile's title and line, which every app shows
/// from the API, so a change needs no app update.
class TileTextButton extends StatelessWidget {
  /// Creates the button for [item].
  const TileTextButton({
    required this.item,
    required this.onChanged,
    super.key,
  });

  /// The tile being edited.
  final HomeLayoutItem item;

  /// Called with the saved text.
  final ValueChanged<TileText> onChanged;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.t.homeLayoutText,
    icon: Icon(
      Icons.edit_note,
      color: item.title != null || item.subtitle != null
          ? context.pao.action
          : null,
    ),
    onPressed: () async {
      final text = await showPaoDialog<TileText>(
        context: context,
        builder: (_) => _TextDialog(
          LocalizedInput(item.title),
          LocalizedInput(item.subtitle),
        ),
      );
      if (text != null) onChanged(text);
    },
  );
}

class _TextDialog extends StatefulWidget {
  const _TextDialog(this.title, this.subtitle);

  final LocalizedInput title;
  final LocalizedInput subtitle;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final _errors = FormErrors();

  @override
  void dispose() {
    widget.title.dispose();
    widget.subtitle.dispose();
    super.dispose();
  }

  void _check(LocalizedInput input, int max) {
    final blank = input.isBlank;
    String? check(TextEditingController c) =>
        blank ? null : checkText(context.t, c.text, max: max);
    _errors
      ..set(input.en, check(input.en))
      ..set(input.bn, check(input.bn));
  }

  void _save() {
    final (title, subtitle) = (widget.title, widget.subtitle);
    _check(title, _titleMax);
    _check(subtitle, _subtitleMax);
    if (!_errors.isEmpty) return setState(() {});
    Navigator.pop<TileText>(context, (
      title: title.isBlank ? null : title.value,
      subtitle: subtitle.isBlank ? null : subtitle.value,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return FormDialog(
      title: t.homeLayoutText,
      onSave: _save,
      children: [
        Text(
          t.homeLayoutTextHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: PaoSpace.md),
        LocalizedFields(
          input: widget.title,
          label: t.homeLayoutTextTitle,
          errors: _errors,
        ),
        const SizedBox(height: PaoSpace.md),
        LocalizedFields(
          input: widget.subtitle,
          label: t.homeLayoutTextSubtitle,
          errors: _errors,
        ),
      ],
    );
  }
}
