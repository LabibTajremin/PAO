import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_draft.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

final List<TextInputFormatter> _digits = [
  FilteringTextInputFormatter.digitsOnly,
];

/// A labelled field writing into the draft as the admin types.
Widget _field(
  String label,
  ValueChanged<String> onChanged, {
  bool number = false,
  String? hint,
  int maxLines = 1,
}) => Padding(
  padding: const EdgeInsets.only(bottom: PaoSpace.md),
  child: PaoTextField(
    label: label,
    hint: hint,
    maxLines: maxLines,
    onChanged: onChanged,
    keyboardType: number ? TextInputType.number : null,
    inputFormatters: number ? _digits : null,
  ),
);

/// Title and text, with the `{first_name}` hint.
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
      _field(
        context.t.campaignTitleField,
        hint: context.t.campaignNameHint('{first_name}'),
        (v) {
          draft.title = v;
          changed();
        },
      ),
      _field(context.t.campaignBodyField, maxLines: 3, (v) {
        draft.body = v;
        changed();
      }),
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
      for (final (label, set, number) in [
        (context.t.campaignPercent, (String v) => draft.percent = v, true),
        (context.t.campaignCap, (String v) => draft.cap = v, true),
        (context.t.campaignPrefix, (String v) => draft.prefix = v, false),
        (context.t.campaignDays, (String v) => draft.days = v, true),
      ])
        SizedBox(
          width: 220,
          child: _field(label, number: number, (v) {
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
    CampaignInputAudienceEnum.one => _field(context.t.campaignCustomer, (v) {
      draft.customer = v;
      changed();
    }),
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
        _field(context.t.campaignArea, (v) {
          draft.area = v;
          changed();
        }),
        _field(context.t.campaignIdle, number: true, (v) {
          draft.idle = v;
          changed();
        }),
      ],
    ),
    CampaignInputAudienceEnum.all => const SizedBox.shrink(),
  };
}
