import 'package:flutter/material.dart';
import 'package:pao_api/pao_api.dart' show Booking;
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Customer name, address, directions and the free in-app call (P-07, P34);
/// the exact address arrives only after acceptance (PRD §5 step 6) and the
/// phone number is never shown.
class CustomerCard extends StatelessWidget {
  /// Creates the card.
  const CustomerCard({
    required this.booking,
    required this.launcher,
    this.onCall,
    super.key,
  });

  /// The job.
  final Booking booking;

  /// Maps.
  final Launcher launcher;

  /// Opens the call screen while the job is active.
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final customer = booking.customer;
    final address = booking.address;
    final lines = [address.line1, address.line2, address.area].nonNulls;
    return PaoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaoListRow(
            leading: PaoAvatar(name: customer?.name ?? '?', size: 40),
            title: customer?.name ?? context.t.jobCustomer,
            subtitle: lines.join(', '),
          ),
          if (booking.address.location case final at?) ...[
            const SizedBox(height: PaoSpace.md),
            PaoButton(
              label: context.t.jobActionNavigate,
              icon: Icons.directions_outlined,
              variant: PaoButtonVariant.soft,
              onPressed: () => launcher.directions(at.lat, at.lng),
            ),
          ],
          if (onCall case final call?) ...[
            const SizedBox(height: PaoSpace.md),
            CallButton(
              name: customer?.name ?? context.t.jobCustomer,
              onPressed: call,
            ),
          ],
        ],
      ),
    );
  }
}
