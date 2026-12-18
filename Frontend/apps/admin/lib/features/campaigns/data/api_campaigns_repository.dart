import 'package:dio/dio.dart';
import 'package:pao_admin/features/campaigns/domain/campaigns_repository.dart';
import 'package:pao_api/pao_api.dart';

/// [CampaignsRepository] on the PAO API.
class ApiCampaignsRepository implements CampaignsRepository {
  /// Creates the repository.
  ApiCampaignsRepository(Dio api)
    : _campaigns = AdminCampaignsApi(api),
      _catalog = AdminCatalogApi(api),
      _people = AdminPeopleApi(api);

  final AdminCampaignsApi _campaigns;
  final AdminCatalogApi _catalog;
  final AdminPeopleApi _people;

  @override
  Future<List<Campaign>> list() async =>
      (await _campaigns.listCampaigns()).data!.items;

  @override
  Future<Campaign> create(CampaignInput input) async =>
      (await _campaigns.createCampaign(campaignInput: input)).data!;

  @override
  Future<Campaign> update(String id, CampaignInput input) async =>
      (await _campaigns.updateCampaign(
        campaignId: id,
        campaignInput: input,
      )).data!;

  @override
  Future<void> delete(String id) => _campaigns.deleteCampaign(campaignId: id);

  @override
  Future<CampaignPreview> preview(CampaignInput input) async =>
      (await _campaigns.previewCampaign(campaignInput: input)).data!;

  @override
  Future<List<Service>> services() async => [
    for (final c in (await _catalog.getAdminCatalog()).data!.categories)
      ...c.services,
  ];

  @override
  Future<AdminCustomerSummary?> findCustomer(String query) async {
    final found = (await _people.listAdminCustomers(q: query)).data!.items;
    return found.isEmpty ? null : found.first;
  }
}
