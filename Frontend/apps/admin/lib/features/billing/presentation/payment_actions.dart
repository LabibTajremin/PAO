import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/billing/domain/billing_repository.dart';
import 'package:pao_admin/features/billing/presentation/payment_dialog.dart';
import 'package:pao_admin/features/billing/presentation/payment_parts.dart';
import 'package:pao_admin/shared/confirm_reason.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_admin/shared/ops/formats.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';

/// Opens [p] and carries out what the admin chose: the whole payment, or in
/// the section of [serviceId] only that part (ADR-0055). True when the
/// payment was sent for a decision, so the lists reload.
Future<bool> reviewPayment(
  BuildContext context,
  BillingRepository repo,
  PaymentSubmission p,
  String? serviceId,
) async {
  final part = partOf(p, serviceId);
  final action = await showPaymentDialog(context, p, part: part);
  if (!context.mounted || action == null) return false;
  final t = context.t;
  if (action == PaymentAction.ledger) {
    context.go(Routes.ledgerOf(p.providerId));
    return false;
  }
  String? reason;
  if (action == PaymentAction.reject) {
    reason = await confirmWithReason(
      context,
      title: t.payRejectTitle,
      confirmLabel: t.payReject,
      minLength: rejectReasonLength.min,
      maxLength: rejectReasonLength.max,
    );
    if (reason == null || !context.mounted) return false;
  }
  final failure = await attempt(
    () => switch (action) {
      PaymentAction.confirmPart => repo.confirmPart(p.id, part!.serviceId),
      PaymentAction.reject => repo.reject(p.id, reason!),
      _ => repo.confirm(p.id),
    },
  );
  if (!context.mounted) return true;
  final done = switch (action) {
    PaymentAction.confirmPart => t.payPartConfirmed(
      context.local(part!.serviceName),
    ),
    PaymentAction.reject => t.payRejected,
    _ => t.payConfirmed,
  };
  showDone(context, context.failureText(failure) ?? done);
  return true;
}
