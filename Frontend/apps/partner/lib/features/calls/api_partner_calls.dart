import 'package:dio/dio.dart';
import 'package:pao_api/pao_api.dart' as pao;
import 'package:pao_core/pao_core.dart';

/// [CallApi] on the partner's job endpoints (P34).
class ApiPartnerCalls implements CallApi {
  /// Creates the client.
  ApiPartnerCalls(Dio api) : _api = pao.ProviderJobsApi(api);

  final pao.ProviderJobsApi _api;

  @override
  Future<CallSession> start(String bookingId) async =>
      _session((await _api.startJobCall(bookingId: bookingId)).data!);

  @override
  Future<CallSession> answer(String callId) async =>
      _session((await _api.answerProviderCall(callId: callId)).data!);

  @override
  Future<void> end(String callId) => _api.endProviderCall(callId: callId);

  @override
  Future<List<CallEntry>> log(String bookingId) async => [
    for (final c in (await _api.listJobCalls(bookingId: bookingId)).data!.items)
      CallEntry(
        id: c.id,
        mine: c.callerSide == pao.CallCallerSideEnum.provider,
        status: c.status.value,
        startedAt: c.startedAt,
        answeredAt: c.answeredAt,
        endedAt: c.endedAt,
      ),
  ];
}

CallSession _session(pao.CallSession s) =>
    CallSession(callId: s.details.id, url: s.url, token: s.token);
