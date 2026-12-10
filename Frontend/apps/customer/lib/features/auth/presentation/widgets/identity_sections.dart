import 'package:flutter/material.dart';
import 'package:pao_customer/features/auth/presentation/profile_setup_state.dart';
import 'package:pao_customer/features/auth/presentation/widgets/setup_step.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Step 1 of set-up (C05): a live selfie, taken with the camera only.
class SelfieSection extends StatelessWidget {
  /// Creates the section.
  const SelfieSection({required this.state, required this.onTake, super.key});

  /// The set-up state.
  final ProfileSetupState state;

  /// Opens the front camera.
  final VoidCallback onTake;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final taken = state.selfie != null;
    return SetupStep(
      title: t.authStepSelfie,
      badge: t.authRequired,
      error: state.problems.contains(SetupProblem.selfie)
          ? t.authSelfieMissing
          : null,
      children: [
        PhotoTile(
          photo: state.selfie,
          title: taken ? t.authSelfieAdded : t.authSelfieTake,
          subtitle: taken ? t.authSelfieAddedBody : t.authSelfieCameraOnly,
          onTap: onTake,
        ),
        if (taken)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(t.authSelfieRetake),
              onPressed: onTake,
            ),
          ),
      ],
    );
  }
}

/// Step 2 of set-up (C05): both sides of the NID, read on the device.
class CardSection extends StatelessWidget {
  /// Creates the section.
  const CardSection({required this.state, required this.onTake, super.key});

  /// The set-up state.
  final ProfileSetupState state;

  /// Opens the rear camera for the front side, or the back when `front` is
  /// false.
  final void Function({required bool front}) onTake;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return SetupStep(
      title: t.authStepCard,
      badge: t.authRequired,
      error: state.problems.contains(SetupProblem.card)
          ? t.authCardMissing
          : null,
      children: [
        PhotoTile(
          photo: state.front,
          title: state.front == null ? t.authCardFront : t.authCardFrontAdded,
          subtitle: t.authCardTake,
          onTap: () => onTake(front: true),
        ),
        PhotoTile(
          photo: state.back,
          title: state.back == null ? t.authCardBack : t.authCardBackAdded,
          subtitle: t.authCardTake,
          onTap: () => onTake(front: false),
        ),
        if (_status(context) case final String status)
          Text(
            status,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.pao.inkMuted),
          ),
      ],
    );
  }

  String? _status(BuildContext context) {
    final read = state.read;
    if (state.reading) return context.t.authCardReading;
    if (read == null) return null;
    return read.isEmpty ? context.t.authCardUnread : context.t.authCardScanned;
  }
}
