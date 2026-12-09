import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/app/services.dart';
import 'package:pao_admin/features/insights/presentation/insights_body.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';

/// Demand, supply and online time for today (A18, ADR-0054).
class InsightsPage extends StatelessWidget {
  /// Creates the page.
  const InsightsPage({required this.services, super.key});

  /// App services.
  final AppServices services;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LoadCubit<Insights>(_load).loading(),
    child: BlocBuilder<LoadCubit<Insights>, ViewState<Insights>>(
      builder: (context, state) {
        final cubit = context.read<LoadCubit<Insights>>();
        return ConsolePage(
          title: context.t.insTitle,
          subtitle: switch (state) {
            ViewData(:final data) => context.t.insUpdated(
              context.when(data.generatedAt, 'h:mm a'),
            ),
            _ => null,
          },
          actions: [
            IconButton(
              tooltip: context.t.dashRefresh,
              icon: const Icon(Icons.refresh),
              onPressed: state is ViewLoading ? null : cubit.load,
            ),
          ],
          child: ViewStateView<Insights>(
            state: state,
            onRetry: cubit.load,
            builder: (_, data) => InsightsBody(data: data),
          ),
        );
      },
    ),
  );

  Future<Insights> _load() async =>
      (await AdminApi(services.api).getInsights()).data!;
}
