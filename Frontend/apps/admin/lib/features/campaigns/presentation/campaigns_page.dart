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
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// Width of the composer beside the list.
const _formWidth = 460.0;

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

  // A new key empties the composer after a send.
  int _round = 0;

  @override
  void dispose() {
    _cubit.close().ignore();
    super.dispose();
  }

  Future<void> _send(CampaignDraft draft) async {
    final outcome = await _cubit.send(draft);
    if (!mounted) return;
    if (outcome == SendOutcome.scheduled) setState(() => _round++);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (outcome) {
            SendOutcome.scheduled => context.t.campaignScheduled,
            SendOutcome.noCustomer => context.t.campaignNoCustomer,
            SendOutcome.failed => context.t.campaignFailed,
          }),
        ),
      );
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
        builder: (context, data) => Padding(
          padding: const EdgeInsets.all(PaoSpace.xxl),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _formWidth,
                child: SingleChildScrollView(
                  child: CampaignForm(
                    key: ValueKey(_round),
                    services: data.services,
                    onSend: _send,
                    pickTime: widget.pickTime ?? pickSendTime,
                  ),
                ),
              ),
              const SizedBox(width: PaoSpace.xxl),
              Expanded(child: CampaignList(campaigns: data.campaigns)),
            ],
          ),
        ),
      ),
    ),
  );
}
