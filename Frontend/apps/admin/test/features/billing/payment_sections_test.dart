import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/app/routes.dart';

import '../../support/harness.dart';
import '../providers/fixtures.dart';

const _list = '/v1/admin/billing/payments';
const _sections = '$_list/sections';
const _plumber = '22222222-2222-2222-2222-222222222222';
const _electric = '11111111-1111-1111-1111-111111111111';

Map<String, Object?> _name(String en) => {'en': en, 'bn': en};

Map<String, Object?> _part(String id, String name, int amount, String s) => {
  'serviceId': id,
  'serviceName': _name(name),
  'amount': amount,
  'status': s,
};

Map<String, Object?> _payment({String plumbing = 'pending'}) => {
  'id': 'p1',
  'providerId': '33333333-3333-3333-3333-333333333333',
  'amount': 62000,
  'method': 'bkash',
  'reference': 'TX-77',
  'status': 'pending',
  'createdAt': '2026-10-08T04:00:00Z',
  'merchant': {'name': 'Rahim Electric Works', 'phone': '+8801712345678'},
  'parts': [
    _part(_electric, 'Electrician', 42000, 'confirmed'),
    _part(_plumber, 'Plumber', 20000, plumbing),
  ],
};

Map<String, Object?> _section(String id, String name, int n, int pending) => {
  'serviceId': id,
  'serviceName': _name(name),
  'payments': n,
  'amount': 20000 * n,
  'pending': pending,
};

Future<Harness> _open(WidgetTester tester, {bool sectionsFail = false}) async {
  desktop(tester);
  final h = Harness.create();
  await h.signIn(tester);
  h.http
    ..onGet(
      _list,
      (s) => s.reply(200, {
        'items': [_payment()],
      }),
    )
    ..onGet(
      _sections,
      (s) => sectionsFail
          ? s.reply(500, apiError('INTERNAL'))
          : s.reply(200, {
              'items': [
                _section(_plumber, 'Plumber', 2, 1),
                _section(_electric, 'Electrician', 1, 0),
              ],
            }),
    );
  await h.pumpApp(tester, Routes.payments);
  return h;
}

RequestOptions _last(Harness h, String path) =>
    h.sent.lastWhere((o) => o.path == path);

Future<void> _pick(WidgetTester tester, Harness h, String label) async {
  await tester.tap(find.textContaining(label));
  await h.settle(tester);
}

void main() {
  testWidgets('a phone finds the merchant, tagged by the sections it pays', (
    tester,
  ) async {
    final h = await _open(tester);
    expect(find.text('Rahim Electric Works'), findsOneWidget);
    expect(find.text('+8801712345678'), findsOneWidget);
    expect(find.text('Electrician'), findsOneWidget);
    expect(find.text('Plumber'), findsOneWidget);
    expect(find.text('Plumber (2) · ৳400 · 1 to confirm'), findsOneWidget);
    expect(find.text('Electrician (1) · ৳200'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0' * 300);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      hasLength(20),
    );
    await tester.enterText(find.byType(TextField), ' 01712 ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await h.settle(tester);
    expect(_last(h, _list).queryParameters['phone'], '01712');
    expect(_last(h, _sections).queryParameters['phone'], '01712');
    expect(find.text('Rahim Electric Works · +8801712345678'), findsOne);
    await choose(tester, h, 'Year: Any', '2026');
    expect(_last(h, _list).queryParameters['year'].toString(), '2026');
    expect(_last(h, _sections).queryParameters['year'].toString(), '2026');
    await _pick(tester, h, 'Plumber (2)');
    expect(_last(h, _list).queryParameters['serviceId'], _plumber);
    expect(find.text('Plumber share'), findsOneWidget);
    expect(find.text('৳200'), findsWidgets);
    expect(find.text('of ৳620'), findsOneWidget);
    await _pick(tester, h, 'All');
    expect(_last(h, _list).queryParameters.containsKey('serviceId'), isFalse);
    expect(find.text('Amount'), findsOneWidget);
  });

  testWidgets('a section confirms only its own part of the payment', (
    tester,
  ) async {
    final h = await _open(tester);
    await _pick(tester, h, 'Plumber (2)');
    h.http.onPost(
      '$_list/p1/parts/$_plumber/confirm',
      (s) => s.reply(200, _payment(plumbing: 'confirmed')),
    );
    await tester.tap(find.text('TX-77'));
    await h.settle(tester);
    expect(find.text('Rahim Electric Works · +8801712345678'), findsWidgets);
    expect(find.text('৳420 · Confirmed'), findsOneWidget);
    await tester.tap(find.text('Confirm Plumber part'));
    await h.settle(tester);
    expect(find.text('Plumber part confirmed.'), findsOneWidget);
    expect(_last(h, _sections), isNotNull);
  });

  testWidgets('a reviewed part cannot be confirmed again', (tester) async {
    final h = await _open(tester);
    await _pick(tester, h, 'Electrician (1)');
    await tester.tap(find.text('TX-77'));
    await h.settle(tester);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Confirm Electrician part'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('without sections the list still opens with only "All"', (
    tester,
  ) async {
    await _open(tester, sectionsFail: true);
    expect(find.text('All'), findsOneWidget);
    expect(find.textContaining('(2)'), findsNothing);
    expect(find.text('TX-77'), findsOneWidget);
  });
}
