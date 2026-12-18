import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pao_ui/pao_ui.dart';

final List<TextInputFormatter> _digits = [
  FilteringTextInputFormatter.digitsOnly,
];

/// A labelled field that starts from [initial] and writes into the draft
/// as the admin types.
class CampaignField extends StatefulWidget {
  /// Creates the field.
  const CampaignField(
    this.label,
    this.onChanged, {
    this.initial = '',
    this.number = false,
    this.hint,
    this.maxLines = 1,
    super.key,
  });

  /// What the field asks for.
  final String label;

  /// Called on every keystroke.
  final ValueChanged<String> onChanged;

  /// The text it starts with.
  final String initial;

  /// Digits only.
  final bool number;

  /// Help under the field.
  final String? hint;

  /// Lines shown.
  final int maxLines;

  @override
  State<CampaignField> createState() => _FieldState();
}

class _FieldState extends State<CampaignField> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: PaoSpace.md),
    child: PaoTextField(
      label: widget.label,
      controller: _text,
      hint: widget.hint,
      maxLines: widget.maxLines,
      onChanged: widget.onChanged,
      keyboardType: widget.number ? TextInputType.number : null,
      inputFormatters: widget.number ? _digits : null,
    ),
  );
}
