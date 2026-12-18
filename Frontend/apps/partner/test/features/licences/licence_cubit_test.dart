import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/app/services.dart';
import 'package:pao_partner/features/licences/data/api_licence_repository.dart';
import 'package:pao_partner/features/licences/domain/licence_repository.dart';
import 'package:pao_partner/features/licences/presentation/licence_form_cubit.dart';

import '../../support/harness.dart';
import '../jobs/fixtures.dart';
import 'licence_fixtures.dart';

void main() {
  final now = DateTime(2026, 10, 9);

  test('the banner picks an expired licence, else the soonest expiry', () {
    final late = licence(expiresOn: '2026-11-01');
    final soon = licence(expiresOn: '2026-10-20');
    final far = licence(expiresOn: '2027-06-01');
    final none = licence(expiresOn: null);
    expect(urgentLicence([far, none], now), isNull);
    expect(urgentLicence([late, soon, far], now), same(soon));
    expect(urgentLicence([soon, late], now), same(soon));
    final expired = licence(expired: true);
    expect(urgentLicence([soon, expired], now), same(expired));
    expect(expiryOf(none), isNull);
  });

  test('the app reads licences on the device unless told otherwise', () async {
    final s = (await Harness.create()).services;
    final services = AppServices(
      sessions: s.sessions,
      permissions: s.permissions,
      locale: s.locale,
      api: s.api,
      prefs: s.prefs,
      online: s.online,
      location: s.location,
      launcher: s.launcher,
      photos: s.photos,
      push: s.push,
      callMedia: s.callMedia,
    );
    expect(services.licenceReader, isA<MlKitLicenceReader>());
  });

  test('the API lists, uploads and saves licences', () async {
    final h = await Harness.create();
    final storage = Dio();
    DioAdapter(dio: storage).onPut(
      'http://s3.test/obj',
      (s) => s.reply(200, null),
      data: Matchers.any,
    );
    final repo = ApiLicenceRepository(h.services.api, storage: storage);
    const path = '/v1/provider/licences';
    h.http
      ..onGet(
        path,
        (s) => s.reply(200, {
          'items': [licenceJson()],
        }),
      )
      ..onPut(
        '$path/$licenceServiceId',
        (s) => s.reply(200, {
          'items': [licenceJson()],
        }),
        data: Matchers.any,
      )
      ..onPost(
        '/v1/provider/uploads',
        (s) => s.reply(201, {
          'mediaId': 'm1',
          'uploadUrl': 'http://s3.test/obj',
          'headers': <String, String>{},
          'expiresAt': '2026-10-09T10:00:00Z',
        }),
        data: Matchers.any,
      )
      ..onPost('/v1/provider/uploads/m1/confirm', (s) => s.reply(200, null));
    expect((await repo.list()).single.number, 'DK0123456L00001');
    expect(await repo.upload(tinyPng), 'm1');
    expect((h.bodyOf('/v1/provider/uploads')! as Map)['purpose'], 'licence');
    await repo.save(
      licenceServiceId,
      LicenceInput(number: 'AB1', expiresOn: '2027-01-01', mediaIds: ['m1']),
    );
    expect(h.bodyOf('$path/$licenceServiceId'), {
      'number': 'AB1',
      'expiresOn': '2027-01-01',
      'mediaIds': ['m1'],
    });
  });

  test('photos upload; the first is read; the form sends once ready', () async {
    final repo = FakeLicenceRepository();
    final reader = FakeLicenceReader()
      ..details = LicenceDetails(number: 'X1', expiresOn: DateTime(2029, 5, 2));
    final cubit = LicenceFormCubit(repo, reader);
    final open = licence(status: 'missing', number: null);
    await cubit.add(null);
    expect(cubit.state.photos, isEmpty);
    final first = cubit.add(tinyPng);
    await pumpEventQueue();
    expect(cubit.state.read?.number, 'X1');
    expect(cubit.state.expiresOn, DateTime(2029, 5, 2));
    await cubit.save(open, 'X1');
    expect(repo.saved, isEmpty, reason: 'the photo is still uploading');
    repo.uploads.single.complete('m1');
    await first;
    expect(cubit.state.uploaded, isTrue);

    final second = cubit.add(tinyPng);
    await pumpEventQueue();
    repo.uploads.last.completeError(const NetworkFailure());
    await second;
    expect(cubit.state.photos.last.failure, isA<NetworkFailure>());
    expect(cubit.state.uploaded, isFalse);
    final again = cubit.retry(1);
    repo.uploads.last.complete('m2');
    await again;

    cubit.expiry(DateTime(2030));
    await cubit.save(open, '  ');
    expect(repo.saved, isEmpty);
    repo.saveError = const NetworkFailure();
    await cubit.save(open, ' X2 ');
    expect(cubit.state.failure, isA<NetworkFailure>());
    await cubit.save(open, ' X2 ');
    final (id, input) = repo.saved.single;
    expect(
      (id, input.number, input.expiresOn),
      (licenceServiceId, 'X2', '2030-01-01'),
    );
    expect(input.mediaIds, ['m1', 'm2']);
    expect(cubit.state.done, isTrue);
    await cubit.close();
  });

  test('a type that asks only for photos sends no number or date', () async {
    final repo = FakeLicenceRepository();
    final cubit = LicenceFormCubit(repo, FakeLicenceReader());
    final photosOnly = licence(
      status: 'missing',
      number: null,
      expiresOn: null,
      asksNumber: false,
      asksExpiry: false,
    );
    final adding = cubit.add(tinyPng);
    await pumpEventQueue();
    repo.uploads.single.complete('m1');
    await adding;
    cubit.expiry(DateTime(2030));
    expect(cubit.ready(photosOnly, ''), isTrue);
    await cubit.save(photosOnly, 'ignored');
    final (_, input) = repo.saved.single;
    expect((input.number, input.expiresOn), (null, null));
    await cubit.close();
  });

  test(
    'a picked date wins over the read one; removed uploads are dropped',
    () async {
      final repo = FakeLicenceRepository();
      final reader = FakeLicenceReader()
        ..details = LicenceDetails(expiresOn: DateTime(2029));
      final cubit = LicenceFormCubit(repo, reader, expiresOn: DateTime(2027))
        ..expiry(DateTime(2028));
      final adding = cubit.add(tinyPng);
      await pumpEventQueue();
      expect(cubit.state.expiresOn, DateTime(2028));
      cubit.remove(0);
      repo.uploads.single.complete('m1');
      await adding;
      expect(cubit.state.photos, isEmpty);
      await cubit.close();
      // An upload that ends after the page closed changes nothing.
      final late = LicenceFormCubit(repo, reader);
      final pending = late.add(tinyPng);
      await pumpEventQueue();
      await late.close();
      repo.uploads.last.complete('m2');
      await pending;
    },
  );
}
