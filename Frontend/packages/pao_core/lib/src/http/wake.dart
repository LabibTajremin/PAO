import 'package:dio/dio.dart';

/// How long a sleeping API host may take to start and answer.
const serverWakeWait = Duration(minutes: 3);

/// Asks the API host to start at app launch, so that it is awake by the time
/// the person has typed a phone number. A sleeping free-plan host takes up to
/// two and a half minutes to answer its first request. Never throws: a failed
/// wake-up only means the next request waits instead.
Future<void> wakeServer(Dio api) async {
  try {
    await api.get<Object?>(
      '/healthz',
      options: Options(receiveTimeout: serverWakeWait),
    );
  } on Object {
    return;
  }
}
