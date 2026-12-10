import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_core/src/calls/call_controls.dart';
import 'package:pao_core/src/calls/call_cubit.dart';
import 'package:pao_core/src/calls/call_elapsed.dart';
import 'package:pao_core/src/calls/call_state.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The call screen: placing a call and talking (C74) or a call ringing this
/// phone (M40). It closes itself a moment after the call ends.
class CallScreen extends StatelessWidget {
  /// Creates the screen for [cubit], calling or called by [name].
  const CallScreen({
    required this.cubit,
    required this.name,
    required this.about,
    this.closeAfter = const Duration(seconds: 2),
    super.key,
  });

  /// The call.
  final CallCubit cubit;

  /// Who is on the other side.
  final String name;

  /// What the call is about, such as the booking number.
  final String about;

  /// How long the last status stays before the screen closes.
  final Duration closeAfter;

  @override
  Widget build(BuildContext context) => BlocConsumer<CallCubit, CallState>(
    bloc: cubit,
    listenWhen: (a, b) => b.phase == CallPhase.ended && a.phase != b.phase,
    listener: (context, _) => unawaited(
      Future<void>.delayed(closeAfter, () {
        if (context.mounted) Navigator.of(context).maybePop();
      }),
    ),
    builder: (context, state) => Scaffold(
      backgroundColor: callInk,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            PaoSpace.xl,
            PaoSpace.xxl,
            PaoSpace.xl,
            PaoSpace.xl,
          ),
          child: Column(
            children: [
              if (state.phase == CallPhase.incoming)
                _Line(PaoL10n.of(context).callIncoming),
              const SizedBox(height: PaoSpace.lg),
              PaoAvatar(name: name, size: 112),
              const SizedBox(height: PaoSpace.lg),
              Text(
                name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(color: callText),
              ),
              const SizedBox(height: PaoSpace.sm),
              _Status(state: state),
              const SizedBox(height: PaoSpace.xs),
              _Line(about),
              const Spacer(),
              _Line(PaoL10n.of(context).callPrivacy, icon: Icons.lock_outline),
              const SizedBox(height: PaoSpace.xl),
              CallControls(cubit: cubit, state: state),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Status extends StatelessWidget {
  const _Status({required this.state});

  final CallState state;

  @override
  Widget build(BuildContext context) {
    final t = PaoL10n.of(context);
    final since = state.since;
    if (state.phase == CallPhase.active && since != null) {
      return CallElapsed(since: since);
    }
    return _Line(switch (state.phase) {
      CallPhase.ringing => t.callRinging,
      CallPhase.ended => switch (state.end) {
        CallEnd.unanswered => t.callEndedUnanswered,
        CallEnd.declined => t.callEndedDeclined,
        CallEnd.failed => t.callEndedFailed,
        _ => t.callEndedHungUp,
      },
      _ => t.callConnecting,
    });
  }
}

class _Line extends StatelessWidget {
  const _Line(this.text, {this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final i = icon;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (i != null) ...[
          Icon(i, size: 16, color: callMuted),
          const SizedBox(width: PaoSpace.xs),
        ],
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: callMuted),
          ),
        ),
      ],
    );
  }
}
