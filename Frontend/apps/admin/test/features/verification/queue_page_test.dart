import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import 'fixtures.dart';

const _queue = '/v1/admin/verifications';
const _sections = '$_queue/sections';

Map<String, dynamic> _lastQueue(Harness h) =>
    h.sent.lastWhere((o) => o.path == _queue).queryParameters;

Future<Harness> _open(
  WidgetTester tester,
  Object? body, {
  int code = 200,
}) async {
  final h = Harness.create();
  await h.signIn(tester);
  h.http.onGet(_queue, (s) => s.reply(code, body));
  await h.pumpApp(tester, Routes.verification);
  return h;
}

void main() {
  testWidgets('the queue lists waiting providers, oldest first', (
    tester,
  ) async {
    desktop(tester);
    final h = await _open(
      tester,
      queue([
        queueRow(id: karim, name: 'Karim Mia', age: 50),
        queueRow(age: 30, pending: ['police_clearance']),
        queueRow(id: 'p3', name: 'Nasima Akter', age: 1),
      ]),
    );
    expect(find.text('Verification queue'), findsOneWidget);
    expect(find.text('Karim Mia'), findsOneWidget);
    expect(find.text('2 days'), findsOneWidget);
    expect(find.text('30 hours'), findsOneWidget);
    expect(find.text('1 hour'), findsOneWidget);
    expect(find.text('Electrician'), findsNWidgets(3));
    expect(find.widgetWithText(PaoBadge, 'National ID'), findsNWidgets(2));
    expect(find.widgetWithText(PaoBadge, 'Police clearance'), findsOne);
    expect(h.sent.last.queryParameters['itemType'], isNull);
    h.http.onGet('$_queue/$rahim', (s) => s.reply(200, reviewJson()));
    await tester.tap(find.text('Rahim Uddin'));
    await h.settle(tester);
    expect(find.text('NID and profile'), findsOneWidget);
  });

  testWidgets('section cards narrow the queue and search finds a phone', (
    tester,
  ) async {
    narrow(tester);
    final h = Harness.create();
    await h.signIn(tester);
    h.http
      ..onGet(_queue, (s) => s.reply(200, queue([queueRow()])))
      ..onGet(
        _sections,
        (s) => s.reply(200, {
          'items': [
            section('nid', reviewers: ['Rumana Haque', 'Sabbir']),
            section('selfie', free: 0, oldest: null),
          ],
        }),
      );
    await h.pumpApp(tester, Routes.verification);
    expect(find.text('Rumana Haque +1'), findsOneWidget);
    expect(find.text('Unassigned'), findsOneWidget);
    expect(find.text('Oldest: 8 Oct, 4:00 PM'), findsOneWidget);
    expect(find.text('3 waiting'), findsNWidgets(2));
    expect(find.text('2 not claimed'), findsOne);
    expect(find.text('+8801711000000'), findsOne);
    await tester.tap(find.text('Live selfie').first);
    await h.settle(tester);
    expect(_lastQueue(h)['itemType'], 'selfie');
    await tester.tap(find.text('Live selfie').first);
    await h.settle(tester);
    expect(_lastQueue(h)['itemType'], isNull);
    await tester.enterText(find.byType(TextField), ' 01711 ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await h.settle(tester);
    expect(_lastQueue(h)['q'], '01711');
    h.http.onGet(_queue, (s) => s.reply(200, queue([])));
    await tester.enterText(find.byType(TextField), 'z' * 300);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await h.settle(tester);
    expect(_lastQueue(h)['q'], hasLength(80));
    expect(find.text('Nothing matches your search'), findsOneWidget);
    expect(find.text('No providers are waiting for review.'), findsNothing);
  });

  testWidgets('the customers side explains there is nothing to review', (
    tester,
  ) async {
    desktop(tester);
    await _open(tester, queue([queueRow()]));
    Finder side(String label) => find.descendant(
      of: find.byWidgetPredicate((w) => w is PaoSegmented),
      matching: find.text(label),
    );
    await tester.tap(side('Customers'));
    await tester.pumpAndSettle();
    expect(find.textContaining('by the phone code'), findsOneWidget);
    expect(find.text('Rahim Uddin'), findsNothing);
    await tester.tap(side('Partners'));
    await tester.pumpAndSettle();
    expect(find.text('Rahim Uddin'), findsOneWidget);
  });

  testWidgets('claim next opens the claimed provider or says none is free', (
    tester,
  ) async {
    desktop(tester);
    final h = Harness.create();
    await h.signIn(tester);
    h.http
      ..onGet(_queue, (s) => s.reply(200, queue([])))
      ..onGet(
        _sections,
        (s) => s.reply(200, {
          'items': [section('nid')],
        }),
      )
      ..onPost('$_sections/nid/claim', (s) => s.reply(200, queue([])));
    await h.pumpApp(tester, Routes.verification);
    await tester.tap(find.text('Claim next'));
    await h.settle(tester);
    expect(find.text('Nothing in this section is free right now.'), findsOne);
    h.http
      ..onPost('$_sections/nid/claim', (s) => s.reply(200, queue([queueRow()])))
      ..onGet('$_queue/$rahim', (s) => s.reply(200, reviewJson()));
    await tester.tap(find.text('Claim next'));
    await h.settle(tester);
    expect(find.text('NID and profile'), findsOneWidget);
  });

  testWidgets('a reviewer without sections is told to ask for one', (
    tester,
  ) async {
    desktop(tester);
    final h = Harness.create();
    await h.signIn(tester);
    h.http
      ..onGet(_queue, (s) => s.reply(200, queue([])))
      ..onGet(_sections, (s) => s.reply(200, {'items': <Object>[]}));
    await h.pumpApp(tester, Routes.verification);
    expect(find.textContaining('no verification sections'), findsOne);
  });

  testWidgets('an empty queue says nobody is waiting', (tester) async {
    desktop(tester);
    await _open(tester, queue([]));
    expect(find.text('No providers are waiting for review.'), findsOneWidget);
  });

  testWidgets('a failed queue can be retried', (tester) async {
    desktop(tester);
    final h = await _open(tester, apiError('INTERNAL'), code: 500);
    expect(find.text('Our service had a problem. Please try again.'), findsOne);
    h.http.onGet(_queue, (s) => s.reply(200, queue([queueRow()])));
    await tester.tap(find.text('Try again'));
    await h.settle(tester);
    expect(find.byType(InkWell), findsWidgets);
    expect(find.text('Rahim Uddin'), findsOneWidget);
  });

  testWidgets('the queue and review read in Bangla', (tester) async {
    desktop(tester);
    final h = Harness.create();
    h.services.locale.select(PaoLocales.bangla);
    await h.signIn(tester);
    h.http.onGet(_queue, (s) => s.reply(200, queue([queueRow(age: 72)])));
    await h.pumpApp(tester, Routes.verification);
    expect(find.text('যাচাইয়ের সারি'), findsOneWidget);
    expect(find.text('ইলেকট্রিশিয়ান'), findsOneWidget);
    expect(find.text('৩ দিন'), findsOneWidget);
    h.http.onGet('$_queue/$rahim', (s) => s.reply(200, reviewJson()));
    await h.go(tester, Routes.reviewOf(rahim));
    expect(find.text('এনআইডি ও প্রোফাইল'), findsOneWidget);
    expect(find.text('১৭ মে ১৯৯০'), findsOneWidget);
  });
}
