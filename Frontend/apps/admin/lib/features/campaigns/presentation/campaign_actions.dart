import 'package:flutter/material.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Save draft, Schedule and Send now under the preview; all off while
/// the draft is incomplete or a save is running.
class CampaignActions extends StatelessWidget {
  /// Creates the buttons.
  const CampaignActions({
    required this.ready,
    required this.sending,
    required this.onDraft,
    required this.onSchedule,
    required this.onNow,
    super.key,
  });

  /// The draft can be saved.
  final bool ready;

  /// A save is running.
  final bool sending;

  /// Keeps it unsent.
  final VoidCallback onDraft;

  /// Asks for a time, then schedules.
  final VoidCallback onSchedule;

  /// Sends within a minute.
  final VoidCallback onNow;

  @override
  Widget build(BuildContext context) {
    final on = ready && !sending;
    return Wrap(
      spacing: PaoSpace.sm,
      runSpacing: PaoSpace.sm,
      children: [
        PaoButton(
          label: context.t.campaignSaveDraft,
          variant: PaoButtonVariant.outline,
          expand: false,
          onPressed: on ? onDraft : null,
        ),
        PaoButton(
          label: context.t.campaignLater,
          variant: PaoButtonVariant.outline,
          expand: false,
          onPressed: on ? onSchedule : null,
        ),
        PaoButton(
          label: context.t.campaignNow,
          expand: false,
          loading: sending,
          onPressed: on ? onNow : null,
        ),
      ],
    );
  }
}
