import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_api/pao_api.dart'
    show Booking, BookingStatus, TimelineEntryActorEnum;
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The button back to home once a job has nothing left to do.
Widget closedHome(BuildContext context) => PaoButton(
  label: context.t.jobBackHome,
  onPressed: () => context.go(Routes.home),
);

/// A cancelled, rejected or timed-out job, with who cancelled it.
class ClosedJob extends StatelessWidget {
  /// Creates the view.
  const ClosedJob({required this.booking, super.key});

  /// The closed job.
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final cancel = booking.timeline
        .where((e) => e.status == BookingStatus.cancelled)
        .lastOrNull;
    return PaoMessageState(
      icon: Icons.event_busy_outlined,
      title: cancel == null ? t.jobClosedTitle : t.jobCancelledTitle,
      message: switch (cancel?.actor) {
        null => null,
        TimelineEntryActorEnum.customer => t.jobCancelledByCustomer,
        _ => t.jobCancelledOther,
      },
      action: closedHome(context),
    );
  }
}
