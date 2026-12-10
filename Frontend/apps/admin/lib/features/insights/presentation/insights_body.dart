import 'package:flutter/material.dart';
import 'package:pao_admin/features/dashboard/presentation/kpi_tile.dart';
import 'package:pao_admin/features/insights/presentation/hour_bars.dart';
import 'package:pao_admin/features/insights/presentation/insight_table.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// Width from which the category and area tables sit side by side.
const _twoColumns = 900.0;

/// The loaded insights: today's counts, busy hours, demand per category and
/// area, and who was online longest.
class InsightsBody extends StatelessWidget {
  /// Creates the body.
  const InsightsBody({required this.data, super.key});

  /// Figures to show.
  final Insights data;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(
      PaoSpace.xxl,
      PaoSpace.sm,
      PaoSpace.xxl,
      PaoSpace.xxl,
    ),
    children: [
      _kpis(context),
      const SizedBox(height: PaoSpace.xxl),
      PaoCard(child: HourBars(hours: data.busyHours)),
      const SizedBox(height: PaoSpace.xxl),
      LayoutBuilder(builder: _tables),
      const SizedBox(height: PaoSpace.xxl),
      _online(context),
    ],
  );

  Widget _kpis(BuildContext context) {
    final t = context.t;
    final today = data.today;
    return Wrap(
      spacing: PaoSpace.lg,
      runSpacing: PaoSpace.lg,
      children: [
        KpiTile(
          icon: Icons.receipt_long_outlined,
          label: t.insRequested,
          value: context.count(today.requested),
        ),
        KpiTile(
          icon: Icons.task_alt,
          label: t.insCompleted,
          value: context.count(today.completed),
        ),
        KpiTile(
          icon: Icons.call_missed_outlined,
          label: t.insMissed,
          value: context.count(today.missed),
        ),
        KpiTile(
          icon: Icons.wifi_tethering,
          label: t.insOnlineNow,
          value: context.count(today.onlineNow),
        ),
        KpiTile(
          icon: Icons.timer_outlined,
          label: t.insAverageOnline,
          value: _duration(context, today.averageOnlineSeconds),
        ),
      ],
    );
  }

  Widget _tables(BuildContext context, BoxConstraints box) {
    final t = context.t;
    final width = box.maxWidth >= _twoColumns
        ? (box.maxWidth - PaoSpace.lg) / 2
        : box.maxWidth;
    InsightCell cell(String text, {bool alert = false}) =>
        (text: text, alert: alert);
    return Wrap(
      spacing: PaoSpace.lg,
      runSpacing: PaoSpace.lg,
      children: [
        SizedBox(
          width: width,
          child: InsightTable(
            title: t.insByCategory,
            headers: [t.insCategory, t.insPartners, t.insToday, t.insMissed],
            empty: t.insNoServices,
            rows: [
              for (final s in data.services)
                [
                  cell(context.local(s.name)),
                  cell(context.count(s.providers)),
                  cell(context.count(s.today)),
                  cell(context.count(s.missed), alert: s.missed > 0),
                ],
            ],
          ),
        ),
        SizedBox(
          width: width,
          child: InsightTable(
            title: t.insAreas,
            headers: [t.insArea, t.insNearby, t.insWeekRequests, t.insGap],
            empty: t.insNoAreas,
            rows: [
              for (final a in data.areas)
                [
                  cell(a.area),
                  cell(context.count(a.providers)),
                  cell(context.count(a.requests)),
                  cell(a.short ? t.insShort : '', alert: a.short),
                ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _online(BuildContext context) {
    final t = context.t;
    return InsightTable(
      title: t.insOnlineTime,
      headers: [t.insPartner, t.insOnline, t.insJobs],
      empty: t.insNoOnline,
      rows: [
        for (final p in data.online)
          [
            (text: p.name, alert: false),
            (text: _duration(context, p.seconds), alert: false),
            (text: context.count(p.jobs), alert: false),
          ],
      ],
    );
  }
}

String _duration(BuildContext context, int seconds) => context.t.insDuration(
  context.count(seconds ~/ 3600),
  context.count(seconds % 3600 ~/ 60).padLeft(2, context.count(0)),
);
