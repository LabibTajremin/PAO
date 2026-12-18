import 'package:pao_admin/features/campaigns/domain/campaigns_repository.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_draft.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';

/// The campaigns so far and the services a segment can name.
typedef CampaignsData = ({List<Campaign> campaigns, List<Service> services});

/// How saving a draft went.
enum SendOutcome {
  /// Scheduled; the list shows it.
  scheduled,

  /// Kept as a draft; the list shows it.
  drafted,

  /// No customer matches the phone or name.
  noCustomer,

  /// The server refused or could not be reached.
  failed,
}

/// A16: lists campaigns, saves, previews and deletes them.
class CampaignsCubit extends LoadCubit<CampaignsData> {
  /// Creates the cubit; call [load] to start.
  CampaignsCubit(CampaignsRepository repo)
    : _repo = repo,
      super(
        () async =>
            (campaigns: await repo.list(), services: await repo.services()),
      );

  final CampaignsRepository _repo;

  /// The request for [draft], with its one customer found first; null when
  /// none matches, and a failure when the search could not run.
  Future<(CampaignInput?, AppFailure?)> _input(
    CampaignDraft draft, {
    bool keep = false,
  }) async {
    if (draft.audience != CampaignInputAudienceEnum.one ||
        draft.customerId != null) {
      return (draft.input(keep: keep), null);
    }
    AdminCustomerSummary? found;
    final failure = await attempt(
      () async => found = await _repo.findCustomer(draft.customer.trim()),
    );
    final input = found == null
        ? null
        : draft.input(customerId: found!.id, keep: keep);
    return (input, failure);
  }

  /// Saves [draft]: a new campaign or the one it reopened, kept as a draft
  /// when [keep].
  Future<SendOutcome> send(CampaignDraft draft, {bool keep = false}) async {
    final (input, lookup) = await _input(draft, keep: keep);
    if (lookup != null) return SendOutcome.failed;
    if (input == null) return SendOutcome.noCustomer;
    final id = draft.editing;
    final failure = await attempt(
      () => id == null ? _repo.create(input) : _repo.update(id, input),
    );
    if (failure != null) return SendOutcome.failed;
    await refresh();
    return keep ? SendOutcome.drafted : SendOutcome.scheduled;
  }

  /// Who [draft] reaches now and what the first of them reads; null when it
  /// cannot be worked out yet.
  Future<CampaignPreview?> preview(CampaignDraft draft) async {
    final (input, lookup) = await _input(draft);
    if (input == null || lookup != null) return null;
    CampaignPreview? shown;
    await attempt(() async => shown = await _repo.preview(input));
    return shown;
  }

  /// Deletes the draft or waiting campaign [id]; false when refused.
  Future<bool> delete(String id) async {
    final failure = await attempt(() => _repo.delete(id));
    if (failure != null) return false;
    await refresh();
    return true;
  }
}
