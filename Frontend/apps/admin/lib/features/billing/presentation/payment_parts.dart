import 'package:flutter/material.dart';
import 'package:pao_admin/features/billing/presentation/billing_labels.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_admin/shared/ops/formats.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// The part of [payment] in the section of [serviceId], if it has one.
PaymentPart? partOf(PaymentSubmission payment, String? serviceId) {
  if (serviceId == null) return null;
  for (final part in payment.parts ?? const <PaymentPart>[]) {
    if (part.serviceId == serviceId) return part;
  }
  return null;
}

TextStyle _muted(BuildContext context) =>
    Theme.of(context).textTheme.bodySmall!
        .copyWith(color: context.pao.inkMuted);

/// The merchant's name over their phone; the short id for a merchant the
/// API could not name.
class MerchantCell extends StatelessWidget {
  /// Creates the cell.
  const MerchantCell(this.payment, {super.key});

  /// The payment whose merchant is shown.
  final PaymentSubmission payment;

  @override
  Widget build(BuildContext context) {
    final m = payment.merchant;
    if (m == null) return Text(shortId(payment.providerId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(m.name, overflow: TextOverflow.ellipsis),
        Text(m.phone, style: _muted(context)),
      ],
    );
  }
}

/// The sections a payment falls in, as tags.
class CategoryTags extends StatelessWidget {
  /// Creates the tags.
  const CategoryTags(this.payment, {super.key});

  /// The tagged payment.
  final PaymentSubmission payment;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: PaoSpace.xs,
    runSpacing: PaoSpace.xs,
    children: [
      for (final part in payment.parts ?? const <PaymentPart>[])
        PaoBadge(label: context.local(part.serviceName), tone: PaoTone.accent),
    ],
  );
}

/// The section's share of a payment over the whole amount, or the amount
/// when no section is open.
class ShareCell extends StatelessWidget {
  /// Creates the cell.
  const ShareCell(this.payment, this.serviceId, {super.key});

  /// The payment.
  final PaymentSubmission payment;

  /// The open section, null for all payments.
  final String? serviceId;

  @override
  Widget build(BuildContext context) {
    final part = partOf(payment, serviceId);
    if (part == null) return PaoMoneyText(payment.amount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        PaoMoneyText(part.amount),
        Text(
          context.t.payShareOf(context.money(payment.amount)),
          style: _muted(context),
        ),
      ],
    );
  }
}
