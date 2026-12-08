import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/features/bazar/data/api_shopping_repository.dart';
import 'package:pao_partner/features/bazar/presentation/receipt_cubit.dart';
import 'package:pao_partner/features/catering/data/api_catering_repository.dart';
import 'package:pao_partner/features/catering/presentation/menu_photos_cubit.dart';
import 'package:pao_partner/features/catering/presentation/setup_cubit.dart';

import '../../support/harness.dart';
import 'catering_fakes.dart';

Dio _storage() {
  final storage = Dio();
  DioAdapter(
    dio: storage,
  ).onPut('http://s3.test/obj', (s) => s.reply(200, null), data: Matchers.any);
  return storage;
}

void _uploads(Harness h) => h.http
  ..onPost(
    '/v1/provider/uploads',
    (s) => s.reply(201, {
      'mediaId': 'm1',
      'uploadUrl': 'http://s3.test/obj',
      'headers': <String, String>{},
      'expiresAt': '2026-12-09T10:00:00Z',
    }),
    data: Matchers.any,
  )
  ..onPost('/v1/provider/uploads/m1/confirm', (s) => s.reply(200, null));

void main() {
  test('the setup cubit fails to load and keeps the radius whole', () async {
    final cubit = SetupCubit(FakeCateringRepository());
    await cubit.load();
    expect(cubit.state.view, isA<ViewFailure<CatererSetup>>());
    cubit.radius(7.4);
    expect(cubit.state.radiusKm, 7);
    await cubit.save();
    expect(cubit.state.saving, isFalse, reason: 'incomplete form');
  });

  test('menu photos upload, go for review and can fail', () async {
    final repo = FakeCateringRepository()..error = Exception('offline');
    final cubit = MenuPhotosCubit(repo);
    await cubit.load();
    expect(cubit.state.view, isA<ViewFailure<List<MenuPhoto>>>());
    await cubit.load();
    await cubit.add(null);
    final first = cubit.add(Uint8List(4));
    expect(cubit.state.uploading, 1);
    repo.uploads.single.complete('m1');
    await first;
    expect((cubit.state.view as ViewData<List<MenuPhoto>>).data, hasLength(1));
    final failed = cubit.add(Uint8List(4));
    repo.uploads.last.completeError(Exception('offline'));
    await failed;
    expect(cubit.state.uploading, 0);
    expect(cubit.state.failure, isNotNull);
    repo.error = Exception('offline');
    await cubit.remove('m1');
    expect(cubit.state.failure, isNotNull);
    final late = cubit.add(Uint8List(4));
    await cubit.close();
    repo.uploads.last.complete('m2');
    await late;
  });

  test('a receipt needs an amount in budget and uploaded photos', () async {
    final repo = FakeShoppingRepository();
    final cubit = ReceiptCubit(repo, 'b1')..amount('abc');
    expect(cubit.state.amountPaisa, isNull);
    cubit.amount('2500');
    expect(cubit.state.badAmount(200000), isTrue);
    cubit.amount('1500');
    expect(cubit.state.input(200000), isNull, reason: 'no photo yet');
    final upload = cubit.add(Uint8List(4));
    expect(cubit.state.input(200000), isNull, reason: 'still uploading');
    repo.uploads.single.completeError(Exception('offline'));
    await upload;
    expect(cubit.state.photos.single.failure, isNotNull);
    final again = cubit.retry(0);
    repo.uploads.last.complete('r1');
    await again;
    expect(cubit.state.input(200000)!.mediaIds, {'r1'});
    for (var i = 0; i < 5; i++) {
      cubit.add(Uint8List(4)).ignore();
    }
    expect(cubit.state.photos, hasLength(ReceiptState.maxPhotos));
    final removed = cubit.state.photos.last.bytes;
    cubit.remove(4);
    repo.uploads.last.complete('gone');
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.photos.any((p) => identical(p.bytes, removed)), isFalse);
    await cubit.close();
    repo.uploads[2].complete('late');
  });

  test('the API repositories upload menu and receipt photos', () async {
    final h = await Harness.create();
    _uploads(h);
    final catering = ApiCateringRepository(h.services.api, storage: _storage());
    expect(await catering.upload(Uint8List(4)), 'm1');
    expect((h.bodyOf('/v1/provider/uploads')! as Map)['purpose'], 'menu_photo');
    final shopping = ApiShoppingRepository(h.services.api, storage: _storage());
    expect(await shopping.upload(Uint8List(4)), 'm1');
    expect((h.bodyOf('/v1/provider/uploads')! as Map)['purpose'], 'receipt');

    h.http
      ..onPost(
        '/v1/provider/catering/photos',
        (s) => s.reply(200, {'items': <Object?>[]}),
        data: Matchers.any,
      )
      ..onPut(
        '/v1/provider/jobs/b1/shopping-receipt',
        (s) => s.reply(200, {
          'bookingId': 'b1',
          'items': <Object?>[],
          'budgetPaisa': 200000,
          'receiptPaisa': 150000,
          'receiptPhotoUrls': <String>[],
        }),
        data: Matchers.any,
      );
    expect(await catering.add(['m1']), isEmpty);
    final saved = await shopping.receipt(
      'b1',
      ShoppingReceiptInput(amountPaisa: 150000, mediaIds: {'m1'}),
    );
    expect(saved.receiptPaisa, 150000);
  });
}
