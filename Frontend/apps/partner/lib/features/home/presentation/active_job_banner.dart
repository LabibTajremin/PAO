import 'package:flutter/material.dart';
import 'package:pao_api/pao_api.dart' show BookingSummary;
import 'package:pao_partner/shared/job_text.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The blue banner for the job in hand on home (M15).
class ActiveJobBanner extends StatelessWidget {
  /// Creates the banner for [job].
  const ActiveJobBanner({required this.job, required this.onTap, super.key});

  /// The active job.
  final BookingSummary job;

  /// Opens the live job.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pao;
    final text = Theme.of(context).textTheme;
    final ink = c.onAction;
    return Material(
      color: c.action,
      borderRadius: BorderRadius.circular(PaoRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PaoRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(PaoSpace.lg),
          child: Row(
            children: [
              Icon(Icons.handyman_rounded, color: ink, size: 32),
              const SizedBox(width: PaoSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t.homeActiveJob,
                      style: text.labelMedium?.copyWith(color: ink),
                    ),
                    Text(
                      context.local(job.serviceName),
                      style: text.titleMedium?.copyWith(color: ink),
                    ),
                    Text(
                      [
                        context.statusText(job.status),
                        ?job.counterpartName,
                      ].join(' · '),
                      style: text.bodySmall?.copyWith(color: ink),
                    ),
                  ],
                ),
              ),
              PaoMoneyText(
                job.total,
                style: text.titleSmall?.copyWith(color: ink),
              ),
              Icon(
                Icons.chevron_right,
                color: ink,
                semanticLabel: context.t.homeActiveJobOpen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
