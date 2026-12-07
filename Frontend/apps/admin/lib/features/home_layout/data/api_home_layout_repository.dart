import 'package:dio/dio.dart';
import 'package:pao_admin/features/home_layout/domain/home_layout_repository.dart';
import 'package:pao_api/pao_api.dart';

/// [HomeLayoutRepository] on the PAO API.
class ApiHomeLayoutRepository implements HomeLayoutRepository {
  /// Creates the repository.
  ApiHomeLayoutRepository(Dio api) : _api = AdminCatalogApi(api);

  final AdminCatalogApi _api;

  @override
  Future<List<HomeLayoutItem>> load(HomeApp app) async =>
      (await _api.getAdminHomeLayout(app: app)).data!.items;

  @override
  Future<List<HomeLayoutItem>> save(
    HomeApp app,
    List<HomeLayoutItem> items,
  ) async => (await _api.saveHomeLayout(
    app: app,
    homeLayoutInput: HomeLayoutInput(items: items),
  )).data!.items;

  @override
  Future<List<Service>> services() async => [
    for (final c in (await _api.getAdminCatalog()).data!.categories)
      ...c.services,
  ];
}
