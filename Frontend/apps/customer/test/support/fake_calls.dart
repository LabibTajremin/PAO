import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_core/pao_core.dart';

import 'harness.dart';

/// Call audio whose other side the test moves.
class FakeCallMedia implements CallMedia {
  /// What the call asked of the media.
  final List<String> calls = [];

  /// The other side.
  final ValueNotifier<CallPeer> other = ValueNotifier(CallPeer.waiting);

  @override
  ValueListenable<CallPeer> get peer => other;

  @override
  Future<void> join(String url, String token) async =>
      calls.add('join $url $token');

  @override
  Future<void> mute({required bool muted}) async => calls.add('mute $muted');

  @override
  Future<void> speaker({required bool on}) async => calls.add('speaker $on');

  @override
  Future<void> leave() async {
    calls.add('leave');
    other.value = CallPeer.left;
  }
}

/// A call as the API returns it.
Map<String, Object?> callJson({
  String id = 'c1',
  String side = 'customer',
  String status = 'ringing',
  String? answeredAt,
  String? endedAt,
}) => {
  'id': id,
  'bookingId': 'b1',
  'callerSide': side,
  'status': status,
  'startedAt': '2026-10-09T04:00:00Z',
  'answeredAt': ?answeredAt,
  'endedAt': ?endedAt,
};

/// A joined call as the API returns it.
Map<String, Object?> sessionJson([String id = 'c1']) => {
  'details': callJson(id: id),
  'url': 'wss://calls.test',
  'token': 'tok',
};

/// Waits on the screen that the call screen closed itself.
Future<void> waitForClose(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

/// The call steps app tests share.
extension CallSteps on Harness {
  /// Taps the free call button for [name], checks the call rings, then hangs
  /// up and waits for the call screen to close (P34); [booking] is the id.
  Future<void> callAndHangUp(
    WidgetTester tester,
    String name, {
    String booking = 'b1',
  }) async {
    http
      ..onPost(
        '/v1/customer/bookings/$booking/calls',
        (s) => s.reply(201, sessionJson()),
      )
      ..onPost(
        '/v1/customer/calls/c1/end',
        (s) => s.reply(200, callJson(status: 'missed')),
      );
    final button = find.text('Call $name, free');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await settle(tester);
    expect(find.text('Ringing…'), findsOneWidget);
    expect(media.calls.last, 'join wss://calls.test tok');
    await tester.tap(find.bySemanticsLabel('End'));
    await settle(tester);
    expect(sent.last.path, '/v1/customer/calls/c1/end');
    await waitForClose(tester);
  }
}
