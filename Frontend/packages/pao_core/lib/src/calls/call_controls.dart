import 'package:flutter/material.dart';
import 'package:pao_core/src/calls/call_cubit.dart';
import 'package:pao_core/src/calls/call_state.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The call screen's ink, the same in light and dark mode so a call always
/// looks like a call (C74).
const callInk = Color(0xFF0E1322);

/// Raised parts of the call screen.
const callCard = Color(0xFF151B2D);

/// Text and icons on [callInk].
const callText = Color(0xFFF3F5FA);

/// Supporting text on [callInk].
const callMuted = Color(0xFFA8B3CC);

/// The buttons at the bottom of the call screen for [state].
class CallControls extends StatelessWidget {
  /// Creates the controls.
  const CallControls({required this.cubit, required this.state, super.key});

  /// The call.
  final CallCubit cubit;

  /// Its current state.
  final CallState state;

  @override
  Widget build(BuildContext context) {
    final t = PaoL10n.of(context);
    final hangUp = CallAction(
      icon: Icons.call_end,
      label: state.phase == CallPhase.incoming ? t.callDecline : t.callHangUp,
      color: PaoColors.danger,
      onPressed: cubit.hangUp,
    );
    final buttons = switch (state.phase) {
      CallPhase.ended => <Widget>[],
      CallPhase.incoming => [
        hangUp,
        CallAction(
          icon: Icons.call,
          label: t.callAnswer,
          color: PaoColors.success,
          onPressed: cubit.answer,
        ),
      ],
      _ => [
        CallAction(
          icon: state.muted ? Icons.mic_off : Icons.mic_none,
          label: t.callMute,
          on: state.muted,
          onPressed: cubit.toggleMute,
        ),
        hangUp,
        CallAction(
          icon: Icons.volume_up_outlined,
          label: t.callSpeaker,
          on: state.speaker,
          onPressed: cubit.toggleSpeaker,
        ),
      ],
    };
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: buttons,
    );
  }
}

/// A round call button with its label underneath.
class CallAction extends StatelessWidget {
  /// Creates the button; [color] fills it, otherwise [on] decides.
  const CallAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.on = false,
    super.key,
  });

  /// The symbol.
  final IconData icon;

  /// The word under it.
  final String label;

  /// What it does.
  final VoidCallback onPressed;

  /// A fixed fill, for hang up and answer.
  final Color? color;

  /// Whether a toggle is on, which inverts its colours.
  final bool on;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        button: true,
        toggled: color == null ? on : null,
        label: label,
        child: Material(
          color: color ?? (on ? callText : callCard),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox.square(
              dimension: 68,
              child: Icon(
                icon,
                color: color == null && on ? callInk : callText,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: PaoSpace.sm),
      ExcludeSemantics(
        child: Text(label, style: const TextStyle(color: callText)),
      ),
    ],
  );
}
