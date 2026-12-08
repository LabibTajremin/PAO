import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_customer/features/booking/data/api_booking_repository.dart';
import 'package:pao_customer/features/booking/presentation/bazar_list_cubit.dart';
import 'package:pao_customer/shared/uploads.dart';

import '../../support/harness.dart';
import 'bazar_fakes.dart';
import 'booking_fixtures.dart';

void main() {
  test('items, limits and budget make the list sendable', () {
    final cubit = BazarListCubit(FakeBazarRepository());
    expect(cubit.state.input, isNull);
    expect(cubit.add('  ', '1 kg'), isFalse);
    expect(cubit.add(' Rice ', ' '), isTrue);
    expect(cubit.state.items.single.quantity, '1');
    cubit.budget('50');
    expect(cubit.state.badBudget, isTrue);
    expect(cubit.state.input, isNull);
    cubit.budget('60000');
    expect(cubit.state.badBudget, isTrue);
    cubit.budget('');
    expect(cubit.state.badBudget, isFalse);
    expect(cubit.state.input, isNull);
    cubit.budget('2000');
    final input = cubit.state.input!;
    expect((input.budgetPaisa, input.listMediaId), (200000, null));
    cubit.remove(0);
    expect(cubit.state.input, isNull);
    for (var i = 0; i < BazarListCubit.maxItems; i++) {
      cubit.add('Item $i', '1');
    }
    expect(cubit.add('One more', '1'), isFalse);
  });

  test('the photo uploads at once; a failure can be retried', () async {
    final repo = FakeBazarRepository();
    final cubit = BazarListCubit(repo)
      ..add('Rice', '5 kg')
      ..budget('500');
    await cubit.photo(null);
    expect(repo.uploads, isEmpty);
    final first = cubit.photo(tinyPng);
    expect(cubit.state.input, isNull, reason: 'still uploading');
    repo.uploads.single.completeError(Exception('offline'));
    await first;
    expect(cubit.state.photoFailed, isTrue);
    final again = cubit.retryPhoto();
    repo.uploads.last.complete('m1');
    await again;
    expect(cubit.state.input!.listMediaId, 'm1');
    cubit.removePhoto();
    expect(cubit.state.photo, isNull);
    await cubit.retryPhoto();
    expect(repo.uploads, hasLength(2));
  });

  test(
    'an upload that ends after a removal or close changes nothing',
    () async {
      final repo = FakeBazarRepository();
      final cubit = BazarListCubit(repo);
      final removed = cubit.photo(tinyPng);
      cubit.removePhoto();
      repo.uploads.single.complete('m1');
      await removed;
      expect(cubit.state.photoId, isNull);
      final failed = cubit.photo(tinyPng);
      cubit.removePhoto();
      repo.uploads.last.completeError(Exception('offline'));
      await failed;
      expect(cubit.state.photoFailed, isFalse);
      final late = cubit.photo(tinyPng);
      await cubit.close();
      repo.uploads.last.complete('m2');
      await late;
    },
  );

  test('the API sends a Bazar order and uploads the list photo', () async {
    final h = await Harness.create();
    final storage = Dio();
    DioAdapter(dio: storage).onPut(
      'http://s3.test/obj',
      (s) => s.reply(200, null),
      data: Matchers.any,
    );
    final repo = ApiBookingRepository(
      h.services.api,
      uploader: customerUploader(h.services.api, storage: storage),
    );
    h.http
      ..onPost(
        '/v1/customer/uploads',
        (s) => s.reply(201, {
          'mediaId': 'm1',
          'uploadUrl': 'http://s3.test/obj',
          'headers': <String, String>{},
          'expiresAt': '2026-10-09T10:00:00Z',
        }),
        data: Matchers.any,
      )
      ..onPost('/v1/customer/uploads/m1/confirm', (s) => s.reply(200, null))
      ..onPost(
        '/v1/customer/bazar-orders',
        (s) => s.reply(201, booking(status: 'requested')),
        data: Matchers.any,
      );
    expect(await repo.uploadListPhoto(tinyPng), 'm1');
    expect((h.bodyOf('/v1/customer/uploads')! as Map)['purpose'], 'bazar_list');
    final order = await repo.createBazar(
      BazarOrderInput(
        booking: BookingCreate(
          providerId: 'p1',
          serviceId: 's1',
          items: [BookingItemInput(subServiceId: 'x1', quantity: 1)],
          timing: Timing.asap,
          addressId: 'a1',
        ),
        list: ShoppingListInput(
          items: [ShoppingItem(name: 'Rice', quantity: '5 kg')],
          budgetPaisa: 50000,
          listMediaId: 'm1',
        ),
      ),
      key: 'k1',
    );
    expect(order.id, isNotEmpty);
    final body = h.bodyOf('/v1/customer/bazar-orders')! as Map;
    expect((body['list'] as Map)['listMediaId'], 'm1');
  });
}
