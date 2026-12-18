import 'package:flutter/material.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// The newest campaigns: what, to whom, when and how many got it.
class CampaignList extends StatelessWidget {
  /// Creates the list.
  const CampaignList({required this.campaigns, super.key});

  /// Newest first.
  final List<Campaign> campaigns;

  String _audience(BuildContext context, CampaignInput i) =>
      switch (i.audience) {
        CampaignInputAudienceEnum.one => context.t.campaignOne,
        CampaignInputAudienceEnum.segment => context.t.campaignSegment,
        CampaignInputAudienceEnum.all => context.t.campaignAll,
      };

  @override
  Widget build(BuildContext context) {
    if (campaigns.isEmpty) {
      return PaoEmptyState(
        icon: Icons.campaign_outlined,
        title: context.t.campaignListEmpty,
      );
    }
    final local = MaterialLocalizations.of(context);
    return ListView(
      children: [
        for (final c in campaigns)
          PaoListRow(
            leading: Icon(
              c.input.kind == InboxKind.offer
                  ? Icons.local_offer_outlined
                  : Icons.mail_outline,
            ),
            title: c.input.title,
            subtitle: [
              _audience(context, c.input),
              local.formatShortDate(c.sentAt ?? c.input.sendAt ?? c.createdAt),
              if (c.status == CampaignStatusEnum.sent)
                context.t.campaignRecipients(
                  c.recipients,
                  context.count(c.recipients),
                ),
            ].join(' · '),
            trailing: PaoBadge(
              label: c.status == CampaignStatusEnum.sent
                  ? context.t.campaignStatusSent
                  : context.t.campaignStatusScheduled,
              tone: c.status == CampaignStatusEnum.sent
                  ? PaoTone.success
                  : PaoTone.accent,
            ),
          ),
      ],
    );
  }
}
