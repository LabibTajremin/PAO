import 'package:dio/dio.dart';
import 'package:pao_api/pao_api.dart' as pao;
import 'package:pao_core/pao_core.dart';

/// [CallApi] on the customer's booking endpoints (P34).
class ApiCustomerCalls implements CallApi {
  /// Creates the client.
  ApiCustomerCalls(Dio api) : _api = pao.CustomerBookingsApi(api);

  final pao.CustomerBookingsApi _api;

  @override
  Future<CallSession> start(String bookingId) async =>
      _session((await _api.startBookingCall(bookingId: bookingId)).data!);

  @override
  Future<CallSession> answer(String callId) async =>
      _session((await _api.answerCustomerCall(callId: callId)).data!);

  @override
  Future<void> end(String callId) => _api.endCustomerCall(callId: callId);

  @override
  Future<List<CallEntry>> log(String bookingId) async => [
    for (final c in (await _api.listBookingCalls(
      bookingId: bookingId,
    )).data!.items)
      CallEntry(
        id: c.id,
        mine: c.callerSide == pao.CallCallerSideEnum.customer,
        status: c.status.value,
        startedAt: c.startedAt,
        answeredAt: c.answeredAt,
        endedAt: c.endedAt,
      ),
  ];
}

CallSession _session(pao.CallSession s) =>
    CallSession(callId: s.details.id, url: s.url, token: s.token);
