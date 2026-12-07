import 'package:pao_admin/features/campaigns/domain/campaigns_repository.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_draft.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';

/// The campaigns so far and the services a segment can name.
typedef CampaignsData = ({List<Campaign> campaigns, List<Service> services});

/// How sending a draft went.
enum SendOutcome {
  /// Scheduled; the list shows it.
  scheduled,

  /// No customer matches the phone or name.
  noCustomer,

  /// The server refused or could not be reached.
  failed,
}

/// A16: lists campaigns and schedules new ones.
class CampaignsCubit extends LoadCubit<CampaignsData> {
  /// Creates the cubit; call [load] to start.
  CampaignsCubit(CampaignsRepository repo)
    : _repo = repo,
      super(
        () async =>
            (campaigns: await repo.list(), services: await repo.services()),
      );

  final CampaignsRepository _repo;

  /// Sends [draft], first finding its one customer if it has one.
  Future<SendOutcome> send(CampaignDraft draft) async {
    String? customerId;
    if (draft.audience == CampaignInputAudienceEnum.one) {
      AdminCustomerSummary? found;
      final failure = await attempt(
        () async => found = await _repo.findCustomer(draft.customer.trim()),
      );
      if (failure != null) return SendOutcome.failed;
      if (found == null) return SendOutcome.noCustomer;
      customerId = found!.id;
    }
    final failure = await attempt(
      () => _repo.create(draft.input(customerId: customerId)),
    );
    if (failure != null) return SendOutcome.failed;
    await refresh();
    return SendOutcome.scheduled;
  }
}
