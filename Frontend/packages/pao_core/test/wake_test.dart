import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_core/pao_core.dart';

import 'support/fake_adapter.dart';

void main() {
  test('wakeServer asks for /healthz with the long wake-up wait', () async {
    final adapter = FakeAdapter()..reply(200, {'status': 'ok'});
    final dio = fakeDio(adapter);
    final before = dio.interceptors.length;
    await wakeServer(dio);
    expect(dio.interceptors, hasLength(before));
    final sent = adapter.requests.single;
    expect(sent.path, '/healthz');
    expect(sent.method, 'GET');
    expect(sent.receiveTimeout, serverWakeWait);
  });

  test('requests made while the host wakes are held, then sent once', () async {
    final awake = Completer<void>();
    final adapter = FakeAdapter()
      ..replies.add((_) async {
        await awake.future;
        return ResponseBody.fromString('', 200);
      })
      ..reply(202, {'expiresInSeconds': 300})
      ..reply(200);
    final dio = fakeDio(adapter);
    final wake = wakeServer(dio);
    final otp = dio.post<Object?>('/v1/auth/otp/request');
    await pumpEventQueue();
    expect(adapter.requests.map((r) => r.path), ['/healthz']);
    awake.complete();
    await wake;
    expect((await otp).statusCode, 202);
    expect(adapter.requests.map((r) => r.path), [
      '/healthz',
      '/v1/auth/otp/request',
    ]);
    expect((await dio.get<Object?>('/x')).statusCode, 200);
  });

  test('a failed wake-up is swallowed and lets held requests go', () async {
    final adapter = FakeAdapter()
      ..fail(DioExceptionType.connectionError)
      ..reply(200);
    final dio = fakeDio(adapter);
    final wake = wakeServer(dio);
    final held = dio.get<Object?>('/v1/me');
    await expectLater(wake, completes);
    expect((await held).statusCode, 200);
  });
}
