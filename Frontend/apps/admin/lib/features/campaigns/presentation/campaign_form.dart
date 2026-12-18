import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_actions.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_draft.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_fields.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_preview.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_time.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

export 'package:pao_admin/features/campaigns/presentation/campaign_time.dart';

/// Saves a draft; [keep] keeps it unsent.
typedef SaveCampaign = Future<void> Function(
  CampaignDraft draft, {
  required bool keep,
});

/// How long typing must pause before the preview is asked for again.
const previewPause = Duration(milliseconds: 400);

/// The A16 composer: the fields on the left, and on the right what the
/// first matching customer will read, with Save draft, Schedule and Send now.
class CampaignForm extends StatefulWidget {
  /// Creates the form, empty or from [initial].
  const CampaignForm({
    required this.services,
    required this.onSend,
    required this.onPreview,
    this.initial,
    this.pickTime = pickSendTime,
    super.key,
  });

  /// The services a segment can name.
  final List<Service> services;

  /// Saves the finished draft.
  final SaveCampaign onSend;

  /// Asks who the draft reaches and what they would read.
  final Future<CampaignPreview?> Function(CampaignDraft draft) onPreview;

  /// A stored draft or waiting campaign to change.
  final CampaignDraft? initial;

  /// Asks for the send time; replaced in tests.
  final PickTime pickTime;

  @override
  State<CampaignForm> createState() => _CampaignFormState();
}

class _CampaignFormState extends State<CampaignForm> {
  late final CampaignDraft _draft = widget.initial ?? CampaignDraft();
  CampaignPreview? _preview;
  Timer? _pause;
  int _asked = 0;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _changed();
  }

  @override
  void dispose() {
    _pause?.cancel();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    _pause?.cancel();
    if (!_draft.isValid) return setState(() => _preview = null);
    _pause = Timer(previewPause, () async {
      // Only the newest question's answer is shown.
      final asked = ++_asked;
      final preview = await widget.onPreview(_draft);
      if (mounted && asked == _asked) setState(() => _preview = preview);
    });
  }

  Future<void> _save({bool keep = false, bool later = false}) async {
    if (later) {
      final at = await widget.pickTime(context);
      if (at == null) return;
      _draft.sendAt = at;
    } else if (!keep) {
      _draft.sendAt = null;
    }
    setState(() => _sending = true);
    await widget.onSend(_draft, keep: keep);
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: PaoSpace.xxl,
    children: [
      Expanded(child: PaoCard(child: _fields(context))),
      SizedBox(width: 380, child: _side()),
    ],
  );

  Widget _fields(BuildContext context) {
    final d = _draft;
    final t = context.t;
    final title = Theme.of(context).textTheme.titleSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: PaoSpace.sm,
      children: [
        Text(t.campaignType, style: title),
        PaoSegmented<InboxKind>(
          segments: {
            InboxKind.offer: t.campaignOffer,
            InboxKind.message: t.campaignMessage,
          },
          selected: d.kind,
          onChanged: (k) => _set(() => d.kind = k),
        ),
        Text(t.campaignAudience, style: title),
        PaoSegmented<CampaignInputAudienceEnum>(
          segments: {
            CampaignInputAudienceEnum.one: t.campaignOne,
            CampaignInputAudienceEnum.segment: t.campaignSegment,
            CampaignInputAudienceEnum.all: t.campaignAll,
          },
          selected: d.audience,
          onChanged: (a) => _set(() => d.audience = a),
        ),
        CampaignAudienceFields(
          draft: d,
          services: widget.services,
          changed: _changed,
        ),
        if (_preview case final p?)
          Text(
            t.campaignMatches(p.matches, context.count(p.matches)),
            style: TextStyle(color: context.pao.successInk),
          ),
        const SizedBox(height: PaoSpace.sm),
        CampaignTextFields(draft: d, changed: _changed),
        if (d.kind == InboxKind.offer)
          CampaignOfferFields(draft: d, changed: _changed),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.campaignPush),
          value: d.push,
          onChanged: (v) => _set(() => d.push = v),
        ),
      ],
    );
  }

  void _set(VoidCallback change) {
    change();
    _changed();
  }

  Widget _side() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: PaoSpace.lg,
    children: [
      CampaignPreviewCard(
        preview: _preview,
        offer: _draft.kind == InboxKind.offer,
      ),
      CampaignActions(
        ready: _draft.isValid,
        sending: _sending,
        onDraft: () => _save(keep: true),
        onSchedule: () => _save(later: true),
        onNow: _save,
      ),
    ],
  );
}
