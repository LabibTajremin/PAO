import 'package:flutter/material.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_draft.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_fields.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// Picks a future date and time; null when the admin cancels either step.
typedef PickTime = Future<DateTime?> Function(BuildContext context);

/// Asks for a date, then a time, from today to a year ahead.
Future<DateTime?> pickSendTime(BuildContext context) async {
  final now = DateTime.now();
  final day = await showDatePicker(
    context: context,
    initialDate: now,
    firstDate: now,
    lastDate: now.add(const Duration(days: 365)),
  );
  if (day == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(now),
  );
  return time == null
      ? null
      : DateTime(day.year, day.month, day.day, time.hour, time.minute);
}

/// The A16 composer: kind, text, offer terms, audience, push and when.
class CampaignForm extends StatefulWidget {
  /// Creates the form; [onSend] schedules the draft.
  const CampaignForm({
    required this.services,
    required this.onSend,
    this.pickTime = pickSendTime,
    super.key,
  });

  /// The services a segment can name.
  final List<Service> services;

  /// Schedules the finished draft.
  final Future<void> Function(CampaignDraft draft) onSend;

  /// Asks for the send time; replaced in tests.
  final PickTime pickTime;

  @override
  State<CampaignForm> createState() => _CampaignFormState();
}

class _CampaignFormState extends State<CampaignForm> {
  final _draft = CampaignDraft();
  bool _later = false;
  bool _sending = false;

  void _changed() => setState(() {});

  Future<void> _when() async {
    final at = await widget.pickTime(context);
    if (at != null) setState(() => _draft.sendAt = at);
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    await widget.onSend(_draft);
    if (mounted) setState(() => _sending = false);
  }

  String _at(BuildContext context, DateTime at) =>
      '${MaterialLocalizations.of(context).formatFullDate(at)} '
      '${TimeOfDay.fromDateTime(at).format(context)}';

  @override
  Widget build(BuildContext context) {
    final d = _draft;
    final ready = d.isValid && (!_later || d.sendAt != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaoSegmented<InboxKind>(
          segments: {
            InboxKind.offer: context.t.campaignOffer,
            InboxKind.message: context.t.campaignMessage,
          },
          selected: d.kind,
          onChanged: (k) => setState(() => d.kind = k),
        ),
        const SizedBox(height: PaoSpace.lg),
        CampaignTextFields(draft: d, changed: _changed),
        if (d.kind == InboxKind.offer)
          CampaignOfferFields(draft: d, changed: _changed),
        Text(
          context.t.campaignAudience,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: PaoSpace.sm),
        PaoSegmented<CampaignInputAudienceEnum>(
          segments: {
            CampaignInputAudienceEnum.all: context.t.campaignAll,
            CampaignInputAudienceEnum.segment: context.t.campaignSegment,
            CampaignInputAudienceEnum.one: context.t.campaignOne,
          },
          selected: d.audience,
          onChanged: (a) => setState(() => d.audience = a),
        ),
        const SizedBox(height: PaoSpace.md),
        CampaignAudienceFields(
          draft: d,
          services: widget.services,
          changed: _changed,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.t.campaignPush),
          value: d.push,
          onChanged: (v) => setState(() => d.push = v),
        ),
        PaoSegmented<bool>(
          segments: {
            false: context.t.campaignNow,
            true: context.t.campaignLater,
          },
          selected: _later,
          onChanged: (v) => setState(() {
            _later = v;
            d.sendAt = null;
          }),
        ),
        if (_later)
          Padding(
            padding: const EdgeInsets.only(top: PaoSpace.sm),
            child: PaoButton(
              label: d.sendAt == null
                  ? context.t.campaignPickTime
                  : _at(context, d.sendAt!),
              icon: Icons.schedule,
              variant: PaoButtonVariant.outline,
              onPressed: _when,
            ),
          ),
        const SizedBox(height: PaoSpace.lg),
        PaoButton(
          label: context.t.campaignSend,
          icon: Icons.send,
          loading: _sending,
          onPressed: ready ? _send : null,
        ),
      ],
    );
  }
}
