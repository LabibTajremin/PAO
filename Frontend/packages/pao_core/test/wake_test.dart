import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_core/pao_core.dart';

import 'support/fake_adapter.dart';

void main() {
  test('wakeServer asks for /healthz with the long wake-up wait', () async {
    final adapter = FakeAdapter()..reply(200, {'status': 'ok'});
    await wakeServer(fakeDio(adapter));
    final sent = adapter.requests.single;
    expect(sent.path, '/healthz');
    expect(sent.method, 'GET');
    expect(sent.receiveTimeout, serverWakeWait);
  });

  test('a failed wake-up is swallowed', () async {
    final adapter = FakeAdapter()..fail(DioExceptionType.receiveTimeout);
    await expectLater(wakeServer(fakeDio(adapter)), completes);
  });
}
