import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Height of the tallest bar.
const _chartHeight = 140.0;

/// Requests per Dhaka hour today; the three busiest hours are darker.
class HourBars extends StatelessWidget {
  /// Creates the chart.
  const HourBars({required this.hours, super.key});

  /// 24 counts, midnight first.
  final List<int> hours;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final caption = Theme.of(context).textTheme.bodySmall;
    final peak = hours.fold(0, math.max);
    final ranked = [...hours]..sort((a, b) => b - a);
    final busy = peak == 0 ? peak + 1 : ranked[math.min(2, hours.length - 1)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.insBusyHours, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: PaoSpace.lg),
        SizedBox(
          height: _chartHeight + 28,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (h, n) in hours.indexed)
                _Bar(hour: h, count: n, peak: peak, busy: n >= busy),
            ],
          ),
        ),
        const SizedBox(height: PaoSpace.sm),
        Text(
          peak == 0
              ? t.insNoRequests
              : t.insBusiest(_hour(context, hours.indexOf(peak))),
          style: caption,
        ),
      ],
    );
  }
}

String _hour(BuildContext context, int h) =>
    '${context.count(h).padLeft(2, context.count(0))}:${context.count(0)}'
    '${context.count(0)}';

class _Bar extends StatelessWidget {
  const _Bar({
    required this.hour,
    required this.count,
    required this.peak,
    required this.busy,
  });

  final int hour;
  final int count;
  final int peak;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final accent = context.pao.accent;
    final label = context.count(hour).padLeft(2, context.count(0));
    return Expanded(
      child: Tooltip(
        message: context.t.insHourTip(
          _hour(context, hour),
          context.count(count),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: peak == 0
                    ? 2
                    : math.max(2, _chartHeight * count / peak),
                decoration: BoxDecoration(
                  color: busy ? accent.primary : accent.soft,
                  borderRadius: BorderRadius.circular(PaoRadius.sm),
                ),
              ),
              Text(label, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}
