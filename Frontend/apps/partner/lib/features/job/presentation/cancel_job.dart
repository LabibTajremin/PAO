import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_api/pao_api.dart' show ProviderCancelInputReasonEnum;
import 'package:pao_partner/features/job/presentation/job_cubit.dart';
import 'package:pao_partner/features/job/presentation/reason_sheet.dart';
import 'package:pao_partner/shared/l10n.dart';

/// Asks why the partner cancels the open job, then cancels it.
Future<void> cancelJob(BuildContext context) async {
  final t = context.t;
  final cubit = context.read<JobCubit>();
  final choice = await showReasonSheet(
    context,
    title: t.jobCancelTitle,
    form: ReasonSheet(
      warning: t.jobCancelWarning,
      confirm: t.jobActionCancel,
      reasons: {
        ProviderCancelInputReasonEnum.emergency: t.jobCancelEmergency,
        ProviderCancelInputReasonEnum.customerUnreachable:
            t.jobCancelUnreachable,
        ProviderCancelInputReasonEnum.unsafeLocation: t.jobCancelUnsafe,
        ProviderCancelInputReasonEnum.other: t.jobCancelOther,
      },
    ),
  );
  if (choice != null) await cubit.cancel(choice.$1, choice.$2);
}
