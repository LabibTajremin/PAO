import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/features/notifications/domain/push_route.dart';

import '../../support/fake_calls.dart';
import '../../support/harness.dart';
import '../job/job_fixtures.dart';

void main() {
  test('a ringing call opens the call screen with the caller', () {
    expect(
      pushRoute({
        'type': 'call_from_customer',
        'callId': 'c9',
        'bookingId': 'b1',
        'title': 'Nusrat is calling',
      }),
      Routes.incomingCallOf('c9', 'Nusrat is calling'),
    );
    expect(Routes.incomingCallOf('c9', 'N'), '/calls/c9?caller=N');
  });

  testWidgets('a tapped call notification rings, answers and hangs up', (
    tester,
  ) async {
    tallScreen(tester);
    final h = await Harness.create();
    await h.signIn(tester);
    h.http
      ..onPut('/v1/provider/device-token', (s) => s.reply(204, null))
      ..onGet(
        '/v1/provider/notifications',
        (s) => s.reply(200, {'items': <Object>[], 'unreadCount': 0}),
      )
      ..onPost(
        '/v1/provider/calls/c9/answer',
        (s) => s.reply(200, sessionJson('c9')),
      )
      ..onPost('/v1/provider/calls/c9/end', (s) => s.reply(200, callJson()));
    await h.pumpApp(tester, Routes.notifications);
    h.push.taps.add({
      'type': 'call_from_customer',
      'callId': 'c9',
      'bookingId': 'b1',
      'title': 'Nusrat is calling',
    });
    await h.settle(tester);
    expect(find.text('Nusrat is calling'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Answer'));
    await h.settle(tester);
    expect(h.media.calls, ['join wss://calls.test tok']);
    h.media.other.value = CallPeer.present;
    await h.settle(tester);
    expect(find.text('00:00'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('End'));
    await h.settle(tester);
    expect(h.sent.last.path, '/v1/provider/calls/c9/end');
    await waitForClose(tester);
    expect(find.text('Nusrat is calling'), findsNothing);
  });

  testWidgets('the job shows its calls, mine and theirs', (tester) async {
    tallScreen(tester);
    final h = await Harness.create();
    await h.signIn(tester);
    h.http
      ..onGet('/v1/provider/jobs/b1', (s) => s.reply(200, booking()))
      ..onGet(
        '/v1/provider/jobs/b1/calls',
        (s) => s.reply(200, {
          'items': [
            callJson(
              side: 'provider',
              status: 'ended',
              answeredAt: '2026-10-09T04:00:00Z',
              endedAt: '2026-10-09T04:01:05Z',
            ),
            callJson(id: 'c2', status: 'missed'),
          ],
        }),
      );
    await h.pumpApp(tester, Routes.job('b1', 'live'));
    expect(find.text('Calls'), findsOneWidget);
    expect(find.text('1 min 5 s'), findsOneWidget);
    expect(find.text('Missed'), findsOneWidget);
    expect(find.textContaining('They called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
