import 'package:dio/dio.dart';
import 'package:pao_api/pao_api.dart';

/// Caterers' menu photos for review (A14, ADR-0051).
abstract interface class MenuPhotoRepository {
  /// Photos in [status], oldest first.
  Future<List<AdminMenuPhoto>> list(MenuPhotoStatus status);

  /// Approves a pending photo so customers see it.
  Future<AdminMenuPhoto> approve(String photoId);

  /// Rejects a pending photo; the partner sees [reason].
  Future<AdminMenuPhoto> reject(String photoId, String reason);
}

/// [MenuPhotoRepository] on the PAO API.
class ApiMenuPhotoRepository implements MenuPhotoRepository {
  /// Creates the repository.
  ApiMenuPhotoRepository(Dio api) : _api = AdminVerificationApi(api);

  final AdminVerificationApi _api;

  @override
  Future<List<AdminMenuPhoto>> list(MenuPhotoStatus status) async =>
      (await _api.listMenuPhotos(status: status)).data!.items;

  @override
  Future<AdminMenuPhoto> approve(String photoId) async =>
      (await _api.approveMenuPhoto(photoId: photoId)).data!;

  @override
  Future<AdminMenuPhoto> reject(String photoId, String reason) async =>
      (await _api.rejectMenuPhoto(
        photoId: photoId,
        statusReason: StatusReason(reason: reason),
      )).data!;
}
