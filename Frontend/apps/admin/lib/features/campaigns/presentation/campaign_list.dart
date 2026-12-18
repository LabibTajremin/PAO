import 'package:flutter/material.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// The newest campaigns: what, to whom, when and how many got it. Unsent
/// ones open in the composer and can be deleted.
class CampaignHistory extends StatelessWidget {
  /// Creates the list.
  const CampaignHistory({
    required this.campaigns,
    required this.onOpen,
    required this.onDelete,
    super.key,
  });

  /// Newest first.
  final List<Campaign> campaigns;

  /// Reopens an unsent campaign.
  final ValueChanged<Campaign> onOpen;

  /// Deletes an unsent campaign.
  final ValueChanged<Campaign> onDelete;

  String _audience(BuildContext context, CampaignInput i) =>
      switch (i.audience) {
        CampaignInputAudienceEnum.one => context.t.campaignOne,
        CampaignInputAudienceEnum.segment => context.t.campaignSegment,
        CampaignInputAudienceEnum.all => context.t.campaignAll,
      };

  PaoBadge _badge(BuildContext context, CampaignStatusEnum status) =>
      switch (status) {
        CampaignStatusEnum.draft => PaoBadge(
          label: context.t.campaignStatusDraft,
        ),
        CampaignStatusEnum.scheduled => PaoBadge(
          label: context.t.campaignStatusScheduled,
          tone: PaoTone.accent,
        ),
        CampaignStatusEnum.sent => PaoBadge(
          label: context.t.campaignStatusSent,
          tone: PaoTone.success,
        ),
      };

  @override
  Widget build(BuildContext context) {
    if (campaigns.isEmpty) {
      return PaoEmptyState(
        icon: Icons.campaign_outlined,
        title: context.t.campaignListEmpty,
      );
    }
    return Column(children: [for (final c in campaigns) _row(context, c)]);
  }

  Widget _row(BuildContext context, Campaign c) {
    final local = MaterialLocalizations.of(context);
    final sent = c.status == CampaignStatusEnum.sent;
    return PaoListRow(
      leading: Icon(
        c.input.kind == InboxKind.offer
            ? Icons.local_offer_outlined
            : Icons.mail_outline,
      ),
      title: c.input.title,
      subtitle: [
        _audience(context, c.input),
        local.formatShortDate(c.sentAt ?? c.input.sendAt ?? c.createdAt),
        if (sent)
          context.t.campaignRecipients(
            c.recipients,
            context.count(c.recipients),
          ),
      ].join(' · '),
      onTap: sent ? null : () => onOpen(c),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _badge(context, c.status),
          if (!sent)
            IconButton(
              tooltip: context.t.campaignDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => onDelete(c),
            ),
        ],
      ),
    );
  }
}
