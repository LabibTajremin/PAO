import 'package:flutter/material.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_areas.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_draft.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_field.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// Title and text, with the placeholders hint.
class CampaignTextFields extends StatelessWidget {
  /// Creates the fields over [draft]; [changed] rebuilds the form.
  const CampaignTextFields({
    required this.draft,
    required this.changed,
    super.key,
  });

  /// What is being written.
  final CampaignDraft draft;

  /// Called after every edit.
  final VoidCallback changed;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      CampaignField(context.t.campaignTitleField, initial: draft.title, (v) {
        draft.title = v;
        changed();
      }),
      CampaignField(
        context.t.campaignBodyField,
        initial: draft.body,
        hint: context.t.campaignTokensHint(
          '{first_name}',
          '{months_since_last}',
          '{area}',
        ),
        maxLines: 3,
        (v) {
          draft.body = v;
          changed();
        },
      ),
    ],
  );
}

/// The discount, its cap, the code prefix and how long the offer lasts.
class CampaignOfferFields extends StatelessWidget {
  /// Creates the fields over [draft].
  const CampaignOfferFields({
    required this.draft,
    required this.changed,
    super.key,
  });

  /// What is being written.
  final CampaignDraft draft;

  /// Called after every edit.
  final VoidCallback changed;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: PaoSpace.md,
    children: [
      for (final (label, initial, set, number) in [
        (
          context.t.campaignPercent,
          draft.percent,
          (String v) => draft.percent = v,
          true,
        ),
        (context.t.campaignCap, draft.cap, (String v) => draft.cap = v, true),
        (
          context.t.campaignPrefix,
          draft.prefix,
          (String v) => draft.prefix = v,
          false,
        ),
        (
          context.t.campaignDays,
          draft.days,
          (String v) => draft.days = v,
          true,
        ),
      ])
        SizedBox(
          width: 220,
          child: CampaignField(label, initial: initial, number: number, (v) {
            set(v);
            changed();
          }),
        ),
    ],
  );
}

/// Who gets it: one customer by phone or name, or the segment rules.
class CampaignAudienceFields extends StatelessWidget {
  /// Creates the fields over [draft], naming [services] for the rule.
  const CampaignAudienceFields({
    required this.draft,
    required this.services,
    required this.changed,
    super.key,
  });

  /// What is being written.
  final CampaignDraft draft;

  /// The services a segment can name.
  final List<Service> services;

  /// Called after every edit.
  final VoidCallback changed;

  @override
  Widget build(BuildContext context) => switch (draft.audience) {
    CampaignInputAudienceEnum.one => CampaignField(
      context.t.campaignCustomer,
      hint: draft.customerId == null ? null : context.t.campaignCustomerKept,
      (v) {
        draft
          ..customer = v
          ..customerId = null;
        changed();
      },
    ),
    CampaignInputAudienceEnum.segment => Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: PaoSpace.md),
          child: DropdownButtonFormField<String?>(
            initialValue: draft.serviceId,
            decoration: InputDecoration(labelText: context.t.campaignService),
            items: [
              DropdownMenuItem(child: Text(context.t.campaignAnyService)),
              for (final s in services)
                DropdownMenuItem(value: s.id, child: Text(s.name.en)),
            ],
            onChanged: (v) {
              draft.serviceId = v;
              changed();
            },
          ),
        ),
        CampaignAreas(draft: draft, changed: changed),
        CampaignField(
          context.t.campaignIdle,
          initial: draft.idle,
          number: true,
          (v) {
            draft.idle = v;
            changed();
          },
        ),
      ],
    ),
    CampaignInputAudienceEnum.all => const SizedBox.shrink(),
  };
}
