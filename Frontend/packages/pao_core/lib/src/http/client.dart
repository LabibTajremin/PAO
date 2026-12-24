import 'package:dio/dio.dart';
import 'package:pao_core/src/env.dart';
import 'package:pao_core/src/http/pinning.dart';
import 'package:pao_core/src/http/request_id.dart';
import 'package:pao_core/src/http/retry.dart';
import 'package:pao_core/src/session/auth_interceptor.dart';
import 'package:pao_core/src/session/session.dart';

/// Options tuned for slow 3G: generous waits, JSON in and out. The receive
/// wait also covers a sleeping free-plan API host, which holds the first
/// request until it has started.
BaseOptions apiOptions(Env env) => BaseOptions(
  baseUrl: env.apiBaseUrl,
  connectTimeout: const Duration(seconds: 15),
  sendTimeout: const Duration(seconds: 30),
  receiveTimeout: const Duration(seconds: 90),
  contentType: Headers.jsonContentType,
);

/// Builds the API client every app uses. [adapter] lets the admin web app send
/// the refresh cookie (`withCredentials`) and tests mock the network; without
/// one, release builds pin the API's key when `PAO_PIN_SHA256` is set.
Dio createApiClient(
  Env env,
  SessionManager sessions, {
  HttpClientAdapter? adapter,
  void Function()? onRefreshed,
}) {
  final transport = adapter ?? pinningAdapter(env);
  Dio build() {
    final dio = Dio(apiOptions(env));
    if (transport != null) dio.httpClientAdapter = transport;
    return dio..interceptors.add(RequestIdInterceptor());
  }

  final dio = build();
  dio.interceptors.addAll([
    AuthInterceptor(
      sessions: sessions,
      dio: dio,
      refresher: build(),
      onRefreshed: onRefreshed,
    ),
    RetryInterceptor(dio),
  ]);
  return dio;
}
