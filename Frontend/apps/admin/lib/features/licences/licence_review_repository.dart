import 'package:dio/dio.dart';
import 'package:pao_api/pao_api.dart';

/// A partner's licences for the review page (A13, ADR-0050).
abstract interface class LicenceReviewRepository {
  /// The partner's licences, one per service that asks for one.
  Future<List<Licence>> list(String providerId);

  /// Approves a pending licence; answers the new list.
  Future<List<Licence>> approve(String providerId, String serviceId);

  /// Rejects a pending licence with [reason]; answers the new list.
  Future<List<Licence>> reject(
    String providerId,
    String serviceId,
    String reason,
  );
}

/// [LicenceReviewRepository] on the PAO API.
class ApiLicenceReviewRepository implements LicenceReviewRepository {
  /// Creates the repository.
  ApiLicenceReviewRepository(Dio api) : _api = AdminVerificationApi(api);

  final AdminVerificationApi _api;

  @override
  Future<List<Licence>> list(String providerId) async =>
      (await _api.listProviderLicences(providerId: providerId)).data!.items;

  @override
  Future<List<Licence>> approve(String providerId, String serviceId) async =>
      (await _api.approveLicence(
        providerId: providerId,
        serviceId: serviceId,
      )).data!.items;

  @override
  Future<List<Licence>> reject(
    String providerId,
    String serviceId,
    String reason,
  ) async => (await _api.rejectLicence(
    providerId: providerId,
    serviceId: serviceId,
    statusReason: StatusReason(reason: reason),
  )).data!.items;
}
