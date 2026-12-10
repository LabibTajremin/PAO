import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/features/licences/domain/licence_repository.dart';
import 'package:pao_partner/shared/uploads.dart';

/// [LicenceRepository] on the PAO API.
class ApiLicenceRepository implements LicenceRepository {
  /// Creates the repository; [storage] sends upload PUTs (tests mock it).
  ApiLicenceRepository(Dio dio, {Dio? storage})
    : _api = ProviderApi(dio),
      _uploader = providerUploader(dio, storage: storage);

  final ProviderApi _api;
  final MediaUploader _uploader;

  @override
  Future<List<Licence>> list() async =>
      (await _api.listMyLicences()).data!.items;

  @override
  Future<String> upload(Uint8List bytes) => _uploader.upload(
    UploadFile(bytes: bytes, purpose: UploadPurpose.licence.value),
  );

  @override
  Future<void> save(String serviceId, LicenceInput input) =>
      _api.saveLicence(serviceId: serviceId, licenceInput: input);
}
