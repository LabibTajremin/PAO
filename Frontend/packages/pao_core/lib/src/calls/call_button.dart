import 'package:flutter/material.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The free in-app call button with the note that numbers stay private
/// (P34). It replaces the dialler, so neither side sees the other's number.
class CallButton extends StatelessWidget {
  /// Creates the button for calling [name].
  const CallButton({required this.name, required this.onPressed, super.key});

  /// Who the call goes to.
  final String name;

  /// Opens the call screen.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = PaoL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaoButton(
          label: t.callStart(name),
          icon: Icons.call_outlined,
          onPressed: onPressed,
        ),
        const SizedBox(height: PaoSpace.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 16, color: context.pao.inkMuted),
            const SizedBox(width: PaoSpace.xs),
            Flexible(
              child: Text(
                t.callPrivacy,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
