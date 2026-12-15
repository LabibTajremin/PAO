import 'package:flutter/material.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_admin/shared/ops/formats.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// The section chips above the payments (A19, ADR-0055): "All", then one
/// per service with its payments, total and parts still to confirm.
class PaymentSectionsBar extends StatelessWidget {
  /// Creates the bar.
  const PaymentSectionsBar({
    required this.sections,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  /// The sections, busiest first.
  final List<PaymentSection> sections;

  /// The open section's service, null for all payments.
  final String? selected;

  /// Called with the service of the chip tapped, null for "All".
  final ValueChanged<String?> onSelect;

  String _label(BuildContext context, PaymentSection s) {
    final head =
        '${context.local(s.serviceName)} (${s.payments}) · '
        '${context.money(s.amount)}';
    if (s.pending == 0) return head;
    return '$head · ${context.t.payToConfirm(s.pending)}';
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: PaoSpace.lg),
    child: Wrap(
      spacing: PaoSpace.sm,
      runSpacing: PaoSpace.sm,
      children: [
        PaoChip(
          label: context.t.payAll,
          selected: selected == null,
          onTap: () => onSelect(null),
        ),
        for (final s in sections)
          PaoChip(
            label: _label(context, s),
            selected: selected == s.serviceId,
            onTap: () => onSelect(s.serviceId),
          ),
      ],
    ),
  );
}

/// The merchant a phone search found, when every payment listed is theirs.
class FoundMerchant extends StatelessWidget {
  /// Creates the line.
  const FoundMerchant({required this.phone, required this.payments, super.key});

  /// The phone searched for; empty hides the line.
  final String phone;

  /// The payments listed.
  final List<PaymentSubmission> payments;

  @override
  Widget build(BuildContext context) {
    final merchants = {for (final p in payments) p.merchant};
    final only = merchants.length == 1 ? merchants.first : null;
    if (phone.isEmpty || only == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: PaoSpace.md),
      child: Text(context.t.payFound(only.name, only.phone)),
    );
  }
}

/// The years a payment can be filtered by, newest first; null is any year.
Map<int?, String> paymentYearOptions(String any, int thisYear) => {
  null: any,
  for (var y = thisYear; y >= _firstYear; y--) y: '$y',
};

// PAO took its first merchant payment in 2026; a year earlier covers tests.
const _firstYear = 2025;
