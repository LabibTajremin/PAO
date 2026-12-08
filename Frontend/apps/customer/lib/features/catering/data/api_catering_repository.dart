import 'package:dio/dio.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_customer/features/catering/domain/catering_repository.dart';
import 'package:pao_customer/features/location/domain/address_repository.dart';

/// [CateringRepository] on the PAO API.
class ApiCateringRepository implements CateringRepository {
  /// Creates the repository.
  ApiCateringRepository(Dio api) : _api = CustomerApi(api);

  final CustomerApi _api;

  @override
  Future<CateringContext> context(String serviceId) async {
    final service = (await _api.getService(serviceId: serviceId)).data!;
    final addresses = (await _api.listAddresses()).data!.items;
    return CateringContext(service: service, address: defaultOf(addresses));
  }

  @override
  Future<List<CatererCard>> caterers({
    required String serviceId,
    required CateringType type,
    required String addressId,
    int? day,
  }) async => (await _api.listCaterers(
    serviceId: serviceId,
    type: type,
    addressId: addressId,
    day: day,
  )).data!.items;

  @override
  Future<Caterer> caterer({
    required String providerId,
    required String serviceId,
    String? addressId,
  }) async => (await _api.getCaterer(
    providerId: providerId,
    serviceId: serviceId,
    addressId: addressId,
  )).data!;
}
