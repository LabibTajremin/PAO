import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import '../catalog/fixtures.dart';

Future<Harness> _open(
  WidgetTester tester, [
  List<Map<String, Object?>>? types,
]) async {
  desktop(tester);
  final h = Harness.create();
  await h.signIn(tester);
  h.http.onGet(licenceTypesPath, (s) => s.reply(200, licenceTypeList(types)));
  await h.pumpApp(tester, Routes.licenceTypes);
  return h;
}

Future<void> _type(WidgetTester tester, String label, String text) async {
  final field = find.descendant(
    of: find.ancestor(
      of: find.text(label),
      matching: find.byType(PaoTextField),
    ),
    matching: find.byType(TextField),
  );
  await tester.enterText(field, text);
  await tester.pump();
}

Future<void> _save(WidgetTester tester, Harness h) async {
  await tester.tap(find.text('Save'));
  await h.settle(tester);
}

void main() {
  testWidgets('a new type needs both names and is listed once saved', (
    tester,
  ) async {
    final h = await _open(tester, []);
    expect(find.text('No licence types yet'), findsOneWidget);
    await tester.tap(find.text('New licence type'));
    await tester.pumpAndSettle();
    await _save(tester, h);
    expect(find.text('New licence type'), findsNWidgets(2));
    expect(h.sent.where((o) => o.method == 'POST'), isEmpty);
    await _type(tester, 'Name (English)', 'Gas licence');
    await _type(tester, 'Name (Bangla)', 'গ্যাস লাইসেন্স');
    await tester.tap(find.text('Services can ask for it'));
    await tester.pump();
    h.http
      ..onPost(
        licenceTypesPath,
        (s) => s.reply(201, licenceType(en: 'Gas licence', active: false)),
        data: Matchers.any,
      )
      ..onGet(
        licenceTypesPath,
        (s) => s.reply(
          200,
          licenceTypeList([licenceType(en: 'Gas licence', active: false)]),
        ),
      );
    await _save(tester, h);
    final post = h.sent.lastWhere((o) => o.method == 'POST');
    expect(jsonDecode(post.data as String), {
      'name': {'en': 'Gas licence', 'bn': 'গ্যাস লাইসেন্স'},
      'active': false,
    });
    expect(find.text('Gas licence'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
  });

  testWidgets('an existing type is edited; a failure stays on the form', (
    tester,
  ) async {
    final h = await _open(tester);
    expect(find.text('In use'), findsOneWidget);
    await tester.tap(find.text('Electrical licence'));
    await tester.pumpAndSettle();
    expect(find.text('Edit licence type'), findsOneWidget);
    const path = '$licenceTypesPath/$licenceTypeId';
    h.http.onPut(
      path,
      (s) => s.reply(500, apiError('internal')),
      data: Matchers.any,
    );
    await _save(tester, h);
    expect(find.text('Edit licence type'), findsOneWidget);
    h.http.onPut(path, (s) => s.reply(200, licenceType()), data: Matchers.any);
    await _save(tester, h);
    expect(find.text('Edit licence type'), findsNothing);
    await tester.tap(find.text('Electrical licence'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Edit licence type'), findsNothing);
  });
}
