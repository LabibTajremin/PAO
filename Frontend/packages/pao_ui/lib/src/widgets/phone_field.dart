import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pao_ui/src/tokens/colors.dart';
import 'package:pao_ui/src/tokens/metrics.dart';

/// The pill-shaped Bangladeshi mobile field of the sign-in sheet (C03, M03): a
/// phone icon, the fixed +880, a hairline and the digits, with an optional
/// error under it.
class PaoPhoneField extends StatelessWidget {
  /// Creates the field; [label] names it for screen readers.
  const PaoPhoneField({
    required this.label,
    required this.controller,
    this.error,
    super.key,
  });

  /// What the field is, read out by screen readers.
  final String label;

  /// Holds the digits after +880.
  final TextEditingController controller;

  /// Shown under the field; null when valid.
  final String? error;

  static const _radius = BorderRadius.all(Radius.circular(32));

  @override
  Widget build(BuildContext context) {
    final c = context.pao;
    final text = Theme.of(context).textTheme;
    final failed = error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: _radius,
            border: Border.all(
              color: failed ? c.dangerInk : c.hairline,
              width: 1.5,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: PaoSpace.lg),
            child: Row(
              children: [
                Icon(Icons.phone_outlined, size: 20, color: c.action),
                const SizedBox(width: PaoSpace.md),
                Text(
                  '+880',
                  style: text.titleMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: PaoSpace.md),
                SizedBox(
                  height: 24,
                  child: VerticalDivider(width: 1, color: c.hairline),
                ),
                const SizedBox(width: PaoSpace.md),
                Expanded(
                  child: Semantics(label: label, child: _input(c, text)),
                ),
              ],
            ),
          ),
        ),
        if (error case final message?)
          Padding(
            padding: const EdgeInsets.only(left: PaoSpace.lg, top: PaoSpace.xs),
            child: Text(
              message,
              style: text.bodySmall!.copyWith(color: c.dangerInk),
            ),
          ),
      ],
    );
  }

  Widget _input(PaoColors c, TextTheme text) => TextField(
    controller: controller,
    keyboardType: TextInputType.phone,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(11),
    ],
    style: text.titleMedium,
    decoration: InputDecoration(
      hintText: '1XXX-XXXXXX',
      hintStyle: text.titleMedium!.copyWith(color: c.inkFaint),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      filled: false,
      contentPadding: const EdgeInsets.symmetric(vertical: PaoSpace.lg),
    ),
  );
}
