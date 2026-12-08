import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/features/bazar/domain/shopping_repository.dart';
import 'package:pao_partner/shared/uploads.dart';

/// [ShoppingRepository] on the PAO API.
class ApiShoppingRepository implements ShoppingRepository {
  /// Creates the repository; [storage] sends upload PUTs (tests mock it).
  ApiShoppingRepository(Dio dio, {Dio? storage})
    : _api = ProviderJobsApi(dio),
      _uploader = providerUploader(dio, storage: storage);

  final ProviderJobsApi _api;
  final MediaUploader _uploader;

  @override
  Future<ShoppingList> list(String bookingId) async =>
      (await _api.getJobShoppingList(bookingId: bookingId)).data!;

  @override
  Future<String> upload(Uint8List bytes) => _uploader.upload(
    UploadFile(bytes: bytes, purpose: UploadPurpose.receipt.value),
  );

  @override
  Future<ShoppingList> receipt(
    String bookingId,
    ShoppingReceiptInput input,
  ) async => (await _api.saveShoppingReceipt(
    bookingId: bookingId,
    shoppingReceiptInput: input,
  )).data!;
}
