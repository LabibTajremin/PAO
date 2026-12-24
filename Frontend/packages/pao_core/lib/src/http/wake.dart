import 'package:dio/dio.dart';

/// How long a sleeping API host may take to start and answer.
const serverWakeWait = Duration(minutes: 3);

const _wakeKey = 'pao.wake';

/// Asks the API host to start at app launch, so that it is awake by the time
/// the person has typed a phone number. A sleeping free-plan host takes up to
/// two and a half minutes to answer its first request, longer than a request
/// may wait, so every other request through [api] is held until this one
/// ends: the host then answers it at once, and nothing is sent twice. Never
/// throws: a failed wake-up only lets the held requests go.
Future<void> wakeServer(Dio api) async {
  final gate = _WakeGate();
  api.interceptors.insert(0, gate);
  try {
    await api.get<Object?>(
      '/healthz',
      options: Options(
        receiveTimeout: serverWakeWait,
        extra: const {_wakeKey: true},
      ),
    );
  } on Object {
    return;
  } finally {
    api.interceptors.remove(gate);
    gate.open();
  }
}

class _WakeGate extends Interceptor {
  final _held = <void Function()>[];

  void open() {
    for (final release in _held) {
      release();
    }
    _held.clear();
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.extra[_wakeKey] == true) return handler.next(options);
    _held.add(() => handler.next(options));
  }
}
