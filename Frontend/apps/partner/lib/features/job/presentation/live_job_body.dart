import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_api/pao_api.dart'
    show Booking, BookingStatus, ExtrasProposalStatusEnum, ServiceModel;
import 'package:pao_core/pao_core.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/features/bazar/domain/shopping_repository.dart';
import 'package:pao_partner/features/bazar/presentation/shopping_card.dart';
import 'package:pao_partner/features/job/presentation/cancel_job.dart';
import 'package:pao_partner/features/job/presentation/closed_job.dart';
import 'package:pao_partner/features/job/presentation/customer_card.dart';
import 'package:pao_partner/features/job/presentation/job_cubit.dart';
import 'package:pao_partner/features/job/presentation/job_items.dart';
import 'package:pao_partner/shared/job_text.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

const List<BookingStatus> _steps = [
  BookingStatus.accepted,
  BookingStatus.onTheWay,
  BookingStatus.arrived,
  BookingStatus.inProgress,
  BookingStatus.completed,
];

// Cancelling is allowed until the start code is entered (PRD §5).
const Set<BookingStatus> _cancellable = {
  BookingStatus.accepted,
  BookingStatus.onTheWay,
  BookingStatus.arrived,
};

// The server allows calls only while the job is under way.
const Set<BookingStatus> _callable = {
  ..._cancellable,
  BookingStatus.inProgress,
};

const Set<BookingStatus> _closed = {
  BookingStatus.cancelled,
  BookingStatus.rejected,
  BookingStatus.timedOut,
};

/// The loaded active job (M17): progress, customer, items and the next
/// action.
class LiveJobBody extends StatelessWidget {
  /// Creates the body; [state] holds a loaded job.
  const LiveJobBody({
    required this.state,
    required this.launcher,
    this.onCall,
    this.calls,
    this.shopping,
    super.key,
  });

  /// The job and the action in flight.
  final JobState state;

  /// Maps.
  final Launcher launcher;

  /// Opens the call screen for the job (P34).
  final void Function(Booking job)? onCall;

  /// Reads the job's calls.
  final Future<List<CallEntry>> Function()? calls;

  /// The Bazar list of a shopping job (ADR-0051).
  final ShoppingRepository? shopping;

  @override
  Widget build(BuildContext context) {
    final b = state.booking!;
    if (_closed.contains(b.status)) return ClosedJob(booking: b);
    final pending = b.pendingExtras;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(PaoSpace.lg),
      children: [
        Text(
          context.local(b.serviceName),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        Text(b.number),
        PaoStatusStepper(
          steps: [for (final s in _steps) context.statusText(s)],
          current: _steps.indexOf(b.status),
        ),
        CustomerCard(
          booking: b,
          launcher: launcher,
          onCall: switch (onCall) {
            final call? when _callable.contains(b.status) => () => call(b),
            _ => null,
          },
        ),
        if (calls case final load?) CallLogLoader(load: load),
        const SizedBox(height: PaoSpace.md),
        JobItems(items: b.items, total: b.total),
        if (shopping case final repo?
            when b.serviceModel == ServiceModel.shoppingList)
          ShoppingCard(
            repository: repo,
            bookingId: b.id,
            shopping: b.status == BookingStatus.inProgress,
            onReceipt: context.read<JobCubit>().refresh,
          ),
        if (pending?.status == ExtrasProposalStatusEnum.pending)
          Text(
            context.t.jobExtrasWaiting(
              formatMoney(pending!.addedTotal, locale: context.lang),
            ),
          ),
        if (state.failure != null)
          Text(
            context.failureText(state.failure)!,
            style: TextStyle(color: context.pao.dangerInk),
          ),
        const SizedBox(height: PaoSpace.lg),
        ..._actions(context, b),
      ],
    );
  }

  List<Widget> _actions(BuildContext context, Booking b) => [
    _primary(context, b),
    if (b.status == BookingStatus.inProgress) ...[
      const SizedBox(height: PaoSpace.sm),
      PaoButton(
        label: context.t.jobActionExtras,
        variant: PaoButtonVariant.outline,
        onPressed: () => _open(context, b, 'extras'),
      ),
    ],
    if (_cancellable.contains(b.status)) ...[
      const SizedBox(height: PaoSpace.sm),
      PaoButton(
        label: context.t.jobActionCancel,
        variant: PaoButtonVariant.ghost,
        onPressed: () => cancelJob(context),
      ),
    ],
  ];

  Widget _primary(BuildContext context, Booking b) {
    final t = context.t;
    final cubit = context.read<JobCubit>();
    PaoButton open(String label, String part) =>
        PaoButton(label: label, onPressed: () => _open(context, b, part));
    return switch (b.status) {
      BookingStatus.accepted || BookingStatus.onTheWay => PaoButton(
        label: b.status == BookingStatus.accepted
            ? t.jobActionOnTheWay
            : t.jobActionArrived,
        loading: state.busy,
        onPressed: cubit.advance,
      ),
      BookingStatus.arrived => open(t.jobActionStart, 'start'),
      BookingStatus.inProgress => open(t.jobActionComplete, 'complete'),
      BookingStatus.completed when b.reviewedByMe != true => open(
        t.jobActionRate,
        'rate',
      ),
      BookingStatus.requested => PaoButton(
        label: t.jobActionOpenRequest,
        onPressed: () => context.go(Routes.requestOf(b.id)),
      ),
      _ => closedHome(context),
    };
  }

  Future<void> _open(BuildContext context, Booking b, String part) async {
    final cubit = context.read<JobCubit>();
    await context.push(Routes.job(b.id, part));
    await cubit.refresh();
  }
}
