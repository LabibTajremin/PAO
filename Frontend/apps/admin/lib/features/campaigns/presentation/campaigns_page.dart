import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/app/services.dart';
import 'package:pao_admin/features/campaigns/data/api_campaigns_repository.dart';
import 'package:pao_admin/features/campaigns/domain/campaigns_repository.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_draft.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_form.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_list.dart';
import 'package:pao_admin/features/campaigns/presentation/campaigns_cubit.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// A16: write an offer or message, choose who gets it and when, and see
/// what went out (ADR-0049).
class CampaignsPage extends StatefulWidget {
  /// Creates the page; [repo] and [pickTime] are replaced in tests.
  const CampaignsPage({
    required this.services,
    this.repo,
    this.pickTime,
    super.key,
  });

  /// App services.
  final AppServices services;

  /// Where campaigns come from.
  final CampaignsRepository? repo;

  /// Asks for a send time.
  final PickTime? pickTime;

  @override
  State<CampaignsPage> createState() => _CampaignsPageState();
}

class _CampaignsPageState extends State<CampaignsPage> {
  late final CampaignsCubit _cubit = CampaignsCubit(
    widget.repo ?? ApiCampaignsRepository(widget.services.api),
  ).loading();

  // A new key empties the composer after a save, or fills it from a
  // reopened campaign.
  int _round = 0;
  CampaignDraft? _editing;

  @override
  void dispose() {
    _cubit.close().ignore();
    super.dispose();
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  void _start([CampaignDraft? draft]) => setState(() {
    _editing = draft;
    _round++;
  });

  Future<void> _send(CampaignDraft draft, {required bool keep}) async {
    final outcome = await _cubit.send(draft, keep: keep);
    if (!mounted) return;
    final t = context.t;
    if (outcome case SendOutcome.scheduled || SendOutcome.drafted) _start();
    _say(switch (outcome) {
      SendOutcome.scheduled => t.campaignScheduled,
      SendOutcome.drafted => t.campaignDrafted,
      SendOutcome.noCustomer => t.campaignNoCustomer,
      SendOutcome.failed => t.campaignFailed,
    });
  }

  Future<void> _delete(Campaign c) async {
    final done = await _cubit.delete(c.id);
    if (!mounted) return;
    if (done && _editing?.editing == c.id) _start();
    _say(done ? context.t.campaignDeleted : context.t.campaignDeleteFailed);
  }

  @override
  Widget build(BuildContext context) => ConsolePage(
    title: context.t.campaignsTitle,
    subtitle: context.t.campaignsSubtitle,
    child: BlocBuilder<CampaignsCubit, ViewState<CampaignsData>>(
      bloc: _cubit,
      builder: (context, state) => ViewStateView<CampaignsData>(
        state: state,
        onRetry: _cubit.load,
        builder: (context, data) => SingleChildScrollView(
          padding: const EdgeInsets.all(PaoSpace.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: PaoSpace.xxl,
            children: [
              CampaignForm(
                key: ValueKey(_round),
                services: data.services,
                initial: _editing,
                onSend: _send,
                onPreview: _cubit.preview,
                pickTime: widget.pickTime ?? pickSendTime,
              ),
              CampaignHistory(
                campaigns: data.campaigns,
                onOpen: (c) => _start(CampaignDraft.from(c)),
                onDelete: _delete,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
