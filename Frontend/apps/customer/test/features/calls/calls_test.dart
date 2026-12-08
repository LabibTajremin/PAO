import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/app/routes.dart';
import 'package:pao_customer/features/notifications/domain/push_route.dart';

import '../../support/harness.dart';
import '../bookings/fixtures.dart';

void main() {
  test('a ringing call opens the call screen with the caller', () {
    expect(
      pushRoute({
        'type': 'call_from_provider',
        'callId': 'c9',
        'bookingId': 'b1',
        'title': 'Rahim is calling',
      }),
      Routes.incomingCallOf('c9', 'Rahim is calling'),
    );
    expect(Routes.incomingCallOf('c9', 'R'), '/calls/c9?caller=R');
    expect(
      pushRoute({'type': 'call_from_provider', 'bookingId': 'b1'}),
      Routes.booking('b1'),
    );
    expect(
      pushRoute({'type': 'missed_call_from_provider', 'bookingId': 'b1'}),
      Routes.booking('b1'),
    );
  });

  testWidgets('a tapped call notification rings, answers and hangs up', (
    tester,
  ) async {
    tall(tester);
    final h = await Harness.create();
    await h.signIn(tester);
    h.http
      ..onPut('/v1/customer/device-token', (s) => s.reply(204, null))
      ..onPost(
        '/v1/customer/calls/c9/answer',
        (s) => s.reply(200, sessionJson('c9')),
      )
      ..onPost('/v1/customer/calls/c9/end', (s) => s.reply(200, callJson()));
    await h.pumpApp(tester);
    h.push.taps.add({
      'type': 'call_from_provider',
      'callId': 'c9',
      'bookingId': 'b1',
      'title': 'Rahim is calling',
    });
    await h.settle(tester);
    expect(find.text('Incoming PAO call'), findsOneWidget);
    expect(find.text('Rahim is calling'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Answer'));
    await h.settle(tester);
    expect(h.media.calls, ['join wss://calls.test tok']);
    h.media.other.value = CallPeer.present;
    await h.settle(tester);
    expect(find.text('00:00'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('End'));
    await h.settle(tester);
    expect(h.sent.last.path, '/v1/customer/calls/c9/end');
    await waitForClose(tester);
    expect(find.text('Incoming PAO call'), findsNothing);
  });

  testWidgets('the booking shows its calls, mine and theirs', (tester) async {
    tall(tester);
    final h = await Harness.create();
    await h.signIn(tester);
    h.http
      ..onGet(
        '/v1/customer/bookings/$bookingId',
        (s) => s.reply(200, booking(status: 'completed')),
      )
      ..onGet(
        '/v1/customer/bookings/$bookingId/calls',
        (s) => s.reply(200, {
          'items': [
            callJson(
              status: 'ended',
              answeredAt: '2026-10-09T04:00:00Z',
              endedAt: '2026-10-09T04:01:05Z',
            ),
            callJson(id: 'c2', side: 'provider', status: 'missed'),
          ],
        }),
      );
    await h.pumpApp(tester, Routes.booking(bookingId));
    expect(find.text('Calls'), findsOneWidget);
    expect(find.text('1 min 5 s'), findsOneWidget);
    expect(find.text('Missed'), findsOneWidget);
    expect(find.textContaining('They called'), findsOneWidget);
    expect(find.byType(CallButton), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
