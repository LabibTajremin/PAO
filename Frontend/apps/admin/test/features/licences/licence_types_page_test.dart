import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/licences/licence_type_table.dart';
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

final Finder _switch = find.descendant(
  of: find.byType(LicenceTypeTable),
  matching: find.byType(Switch),
);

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
      'asksNumber': true,
      'asksExpiry': true,
    });
    expect(find.text('Gas licence'), findsOneWidget);
    expect(find.text('Not used yet'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('the issuer needs both languages; the asks are sent as set', (
    tester,
  ) async {
    final h = await _open(tester, []);
    await tester.tap(find.text('New licence type'));
    await tester.pumpAndSettle();
    await _type(tester, 'Name (English)', 'Trade licence');
    await _type(tester, 'Name (Bangla)', 'ট্রেড লাইসেন্স');
    await _type(tester, 'Issued by (English)', 'City Corporation');
    await _save(tester, h);
    expect(h.sent.where((o) => o.method == 'POST'), isEmpty);
    await _type(tester, 'Issued by (Bangla)', 'সিটি কর্পোরেশন');
    await tester.tap(find.text('Ask for licence number'));
    await tester.tap(find.text('Ask for expiry date'));
    await tester.pump();
    h.http.onPost(
      licenceTypesPath,
      (s) => s.reply(201, licenceType()),
      data: Matchers.any,
    );
    await _save(tester, h);
    final post = h.sent.lastWhere((o) => o.method == 'POST');
    expect(jsonDecode(post.data as String), {
      'name': {'en': 'Trade licence', 'bn': 'ট্রেড লাইসেন্স'},
      'active': true,
      'issuedBy': {'en': 'City Corporation', 'bn': 'সিটি কর্পোরেশন'},
      'asksNumber': false,
      'asksExpiry': false,
    });
  });

  testWidgets('the table shows issuer, asks and services; the switch saves', (
    tester,
  ) async {
    final h = await _open(tester, [
      licenceType(
        issuedBy: {'en': 'BERC', 'bn': 'বিইআরসি'},
        asksExpiry: false,
        usedBy: [
          {
            'serviceId': 's1',
            'name': {'en': 'Wiring', 'bn': 'ওয়্যারিং'},
            'requirement': 'required',
          },
          {
            'serviceId': 's2',
            'name': {'en': 'Fan fitting', 'bn': 'ফ্যান'},
            'requirement': 'optional',
          },
        ],
      ),
    ]);
    for (final label in ['Issued by', 'Number', 'Expiry', 'Used by']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('BERC'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);
    expect(find.text('Wiring, Fan fitting'), findsOneWidget);
    const path = '$licenceTypesPath/$licenceTypeId';
    h.http.onPut(
      path,
      (s) => s.reply(200, licenceType(active: false)),
      data: Matchers.any,
    );
    await tester.tap(_switch);
    await h.settle(tester);
    final put = h.sent.lastWhere((o) => o.method == 'PUT');
    expect(jsonDecode(put.data as String), {
      'name': {'en': 'Electrical licence', 'bn': 'বৈদ্যুতিক লাইসেন্স'},
      'active': false,
      'issuedBy': {'en': 'BERC', 'bn': 'বিইআরসি'},
      'asksNumber': true,
      'asksExpiry': false,
    });
  });

  testWidgets('an existing type is edited; a failure stays on the form', (
    tester,
  ) async {
    final h = await _open(tester);
    expect(_switch, findsOneWidget);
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
