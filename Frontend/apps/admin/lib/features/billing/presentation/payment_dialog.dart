import 'package:flutter/material.dart';
import 'package:pao_admin/features/billing/presentation/billing_labels.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_admin/shared/ops/formats.dart';
import 'package:pao_admin/shared/ops/layout.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// What the admin chose to do with a submission.
enum PaymentAction {
  /// Credit the ledger.
  confirm,

  /// Confirm the open section's part only.
  confirmPart,

  /// Refuse it with a reason.
  reject,

  /// Open the merchant's ledger.
  ledger,
}

/// Shows [payment] with the actions it allows; resolves with the choice.
/// In a section, [part] is that section's share, confirmed on its own.
Future<PaymentAction?> showPaymentDialog(
  BuildContext context,
  PaymentSubmission payment, {
  PaymentPart? part,
}) => showPaoDialog<PaymentAction>(
  context: context,
  builder: (context) => _PaymentDialog(payment: payment, part: part),
);

class _PaymentDialog extends StatelessWidget {
  const _PaymentDialog({required this.payment, this.part});

  final PaymentSubmission payment;
  final PaymentPart? part;

  List<Widget> _facts(BuildContext context) {
    final t = context.t;
    final p = payment;
    final reviewed = p.reviewedAt;
    final reason = p.reason;
    return [
      StatusCell(
        label: paymentStatusLabel(t, p.status),
        tone: paymentStatusTone(p.status),
      ),
      Fact(t.payMerchant, switch (p.merchant) {
        final m? => '${m.name} · ${m.phone}',
        null => p.providerId,
      }),
      Fact(t.payMethod, paymentMethodLabel(t, p.method)),
      Fact(t.payReference, p.reference),
      Fact(t.paySubmitted, context.when(p.createdAt)),
      if (reviewed != null) Fact(t.payReviewed, context.when(reviewed)),
      if (reason != null) Fact(t.payReason, reason),
      for (final part in p.parts ?? const <PaymentPart>[])
        Fact(
          context.local(part.serviceName),
          '${context.money(part.amount)} · '
          '${paymentStatusLabel(t, part.status)}',
        ),
    ];
  }

  Widget _confirm(BuildContext context) {
    final t = context.t;
    final part = this.part;
    if (part == null) {
      return FilledButton(
        onPressed: () => Navigator.pop(context, PaymentAction.confirm),
        child: Text(t.payConfirm),
      );
    }
    return FilledButton(
      onPressed: part.status == PaymentSubmissionStatus.pending
          ? () => Navigator.pop(context, PaymentAction.confirmPart)
          : null,
      child: Text(t.payConfirmPart(context.local(part.serviceName))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final p = payment;
    return AlertDialog(
      title: Text(context.money(p.amount)),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [..._facts(context)],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, PaymentAction.ledger),
          child: Text(t.payViewLedger),
        ),
        if (p.status == PaymentSubmissionStatus.pending) ...[
          OutlinedButton(
            onPressed: () => Navigator.pop(context, PaymentAction.reject),
            child: Text(t.payReject),
          ),
          _confirm(context),
        ],
      ],
    );
  }
}
