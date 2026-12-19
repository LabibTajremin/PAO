import 'package:flutter/material.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// "What Sakib sees in Inbox": the first matching customer's own copy, as
/// the customer app's offer card shows it (A16).
class CampaignPreviewCard extends StatelessWidget {
  /// Creates the card; [preview] is null until the draft can be previewed.
  const CampaignPreviewCard({
    required this.preview,
    required this.offer,
    super.key,
  });

  /// The server's preview, if there is one yet.
  final CampaignPreview? preview;

  /// Whether the draft is an offer.
  final bool offer;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final sample = preview?.sample;
    return PaoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: PaoSpace.md,
        children: [
          Text(
            sample == null
                ? t.campaignPreviewTitle
                : t.campaignPreviewFor(sample.name.split(' ').first),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (sample == null)
            Text(
              preview == null ? t.campaignPreviewWaiting : t.campaignNoMatch,
              style: TextStyle(color: context.pao.inkMuted),
            )
          else
            _Copy(sample: sample, offer: offer),
        ],
      ),
    );
  }
}

class _Copy extends StatelessWidget {
  const _Copy({required this.sample, required this.offer});

  final CampaignSample sample;
  final bool offer;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final pao = context.pao;
    final text = Theme.of(context).textTheme;
    final ink = pao.onAction;
    final first = sample.name.split(' ').first;
    final ends = sample.expiresAt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: pao.action,
        borderRadius: BorderRadius.circular(PaoRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PaoSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: PaoSpace.sm,
          children: [
            Text(
              offer ? t.campaignForYou(first) : t.campaignFromPao,
              style: text.labelMedium!.copyWith(color: ink),
            ),
            Text(sample.title, style: text.titleLarge!.copyWith(color: ink)),
            Text(sample.body, style: text.bodyMedium!.copyWith(color: ink)),
            if (sample.code case final code?)
              Text(
                '${t.campaignCode}: $code',
                style: text.titleSmall!.copyWith(color: ink),
              ),
            if (ends != null)
              Text(
                t.campaignEnds(context.when(ends, 'd MMM')),
                style: text.labelSmall!.copyWith(color: ink),
              ),
          ],
        ),
      ),
    );
  }
}
