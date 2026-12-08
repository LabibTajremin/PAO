import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/features/catering/domain/catering_repository.dart';
import 'package:pao_partner/shared/uploads.dart';

/// [CateringRepository] on the PAO API.
class ApiCateringRepository implements CateringRepository {
  /// Creates the repository; [storage] sends upload PUTs (tests mock it).
  ApiCateringRepository(Dio dio, {Dio? storage})
    : _api = ProviderApi(dio),
      _uploader = providerUploader(dio, storage: storage);

  final ProviderApi _api;
  final MediaUploader _uploader;

  @override
  Future<CatererSetup> setup() async => (await _api.getCatererSetup()).data!;

  @override
  Future<CatererSetup> save(CatererSetupInput input) async =>
      (await _api.saveCatererSetup(catererSetupInput: input)).data!;

  @override
  Future<List<MenuPhoto>> photos() async =>
      (await _api.listMyMenuPhotos()).data!.items;

  @override
  Future<String> upload(Uint8List bytes) => _uploader.upload(
    UploadFile(bytes: bytes, purpose: UploadPurpose.menuPhoto.value),
  );

  @override
  Future<List<MenuPhoto>> add(List<String> mediaIds) async =>
      (await _api.addMenuPhotos(
        menuPhotosInput: MenuPhotosInput(mediaIds: mediaIds.toSet()),
      )).data!.items;

  @override
  Future<List<MenuPhoto>> remove(String id) async =>
      (await _api.deleteMenuPhoto(photoId: id)).data!.items;
}
