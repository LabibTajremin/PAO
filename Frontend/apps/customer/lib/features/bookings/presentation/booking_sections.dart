import 'package:flutter/material.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/bookings/domain/bookings_repository.dart';
import 'package:pao_customer/features/bookings/presentation/status_labels.dart';
import 'package:pao_customer/l10n/generated/customer_localizations.dart';
import 'package:pao_customer/shared/formats.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_customer/shared/photos.dart';
import 'package:pao_ui/pao_ui.dart';

/// The provider of a booking, with the free call button while the job is
/// live (P34).
class BookingProviderCard extends StatelessWidget {
  /// Creates the card; [onCall] is set while calling makes sense.
  const BookingProviderCard({required this.provider, this.onCall, super.key});

  /// The provider.
  final BookingParty provider;

  /// Opens the call screen.
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final photo = provider.photoUrl;
    final rating = provider.rating;
    final call = onCall;
    return PaoCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaoListRow(
            leading: PaoAvatar(name: provider.name, image: networkPhoto(photo)),
            title: provider.name,
            subtitle: rating == null
                ? null
                : context.t.bookingsRatingSummary(
                    context.rating(rating),
                    context.count(provider.ratingCount ?? 0),
                  ),
          ),
          if (call != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                PaoSpace.lg,
                0,
                PaoSpace.lg,
                PaoSpace.lg,
              ),
              child: CallButton(name: provider.name, onPressed: call),
            ),
        ],
      ),
    );
  }
}

/// Why a booking ended without the job (C57): who stopped it, the reason and
/// that nothing was charged.
class EndedNote extends StatelessWidget {
  /// Creates the note for [booking], whose status is one of [endedStatuses].
  const EndedNote({required this.booking, super.key});

  /// The ended booking.
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final last = booking.timeline.lastOrNull;
    final reason = last?.reason;
    final lines = [
      if (booking.status == BookingStatus.cancelled) ?_who(t, last?.actor),
      if (reason != null && reason.isNotEmpty)
        t.bookingsEndedReason(endedReasonLabel(t, reason)),
      t.bookingsNoCharge,
    ];
    return PaoCard(
      highlighted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_title(t), style: Theme.of(context).textTheme.titleMedium),
          for (final line in lines) Text(line),
        ],
      ),
    );
  }

  String _title(CustomerL10n t) => switch (booking.status) {
    BookingStatus.rejected => t.bookingsRejectedTitle,
    BookingStatus.timedOut => t.bookingsTimedOutTitle,
    _ => t.bookingsCancelledTitle,
  };

  String? _who(CustomerL10n t, TimelineEntryActorEnum? actor) =>
      switch (actor) {
        TimelineEntryActorEnum.customer => t.bookingsCancelledByYou,
        TimelineEntryActorEnum.provider => t.bookingsCancelledByProvider,
        null => null,
        _ => t.bookingsCancelledByPao,
      };
}
