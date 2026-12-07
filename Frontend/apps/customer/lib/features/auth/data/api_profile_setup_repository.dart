import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/auth/domain/profile_setup_repository.dart';
import 'package:pao_customer/shared/uploads.dart';

/// [ProfileSetupRepository] on the PAO API.
class ApiProfileSetupRepository implements ProfileSetupRepository {
  /// Creates the repository; [onSaved] receives the stored profile.
  ApiProfileSetupRepository(
    Dio api, {
    required this.onSaved,
    MediaUploader? uploader,
  }) : _api = CustomerApi(api),
       _uploader = uploader ?? customerUploader(api);

  final CustomerApi _api;
  final MediaUploader _uploader;

  /// Called with the profile the API stored.
  final void Function(CustomerProfile profile) onSaved;

  @override
  Future<void> save({
    required String name,
    required String language,
    Uint8List? photo,
    IdentityDraft? identity,
  }) async {
    final mediaId = await _upload(photo, UploadPurpose.avatar);
    final id = identity;
    final email = id?.email.trim();
    final nid = id?.nidNumber.replaceAll(' ', '');
    final res = await _api.updateCustomerProfile(
      customerProfileUpdate: CustomerProfileUpdate(
        name: name.trim(),
        language: Language.values.firstWhere((l) => l.value == language),
        photoMediaId: mediaId,
        gender: id == null
            ? null
            : CustomerGender.values.firstWhere((g) => g.value == id.gender),
        dateOfBirth: id?.dateOfBirth.toIso8601String().substring(0, 10),
        email: email == null || email.isEmpty ? null : email,
        nidNumber: nid == null || nid.isEmpty ? null : nid,
        presentAddress: _given(id?.presentAddress),
        permanentAddress: _given(id?.permanentAddress),
        selfieMediaId: await _upload(id?.selfie, UploadPurpose.selfie),
        nidFrontMediaId: await _upload(id?.front, UploadPurpose.nidFront),
        nidBackMediaId: await _upload(id?.back, UploadPurpose.nidBack),
      ),
    );
    onSaved(res.data!);
  }

  /// Null for a blank field, so set-up leaves it unset rather than clearing it.
  String? _given(String? text) {
    final value = text?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  Future<String?> _upload(Uint8List? bytes, UploadPurpose purpose) async =>
      bytes == null
      ? null
      : await _uploader.upload(
          UploadFile(bytes: bytes, purpose: purpose.value),
        );
}
