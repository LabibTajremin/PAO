import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/licences/reminder_card.dart';
import 'package:pao_admin/features/licences/reminder_rules.dart';

import '../../support/harness.dart';
import '../catalog/fixtures.dart';
import '../settings/fixtures.dart';

const _days = '$settingsPath/$reminderDaysKey';
const _repeat = '$settingsPath/$reminderRepeatKey';

Map<String, Object?> _settings({String days = '30,7,1', String repeat = '7'}) =>
    {
      'items': [
        setting(reminderDaysKey, 'days', days),
        setting(reminderRepeatKey, 'integer', repeat),
      ],
    };

Future<Harness> _open(
  WidgetTester tester, {
  List<String>? permissions,
  Map<String, Object?>? settings,
}) async {
  desktop(tester);
  final h = Harness.create();
  await h.signIn(tester, permissions: permissions);
  h.http
    ..onGet(licenceTypesPath, (s) => s.reply(200, licenceTypeList()))
    ..onGet(settingsPath, (s) => s.reply(200, settings ?? _settings()));
  await h.pumpApp(tester, Routes.licenceTypes);
  return h;
}

Finder _chip(String label) =>
    find.widgetWithText(FilterChip, label).hitTestable();

bool _picked(WidgetTester tester, String label) =>
    tester.widget<FilterChip>(find.widgetWithText(FilterChip, label)).selected;

Future<void> _saveCard(WidgetTester tester, Harness h) async {
  await tester.tap(
    find.descendant(of: find.byType(ReminderCard), matching: find.text('Save')),
  );
  await h.settle(tester);
}

void main() {
  test('stored days read largest first and bad parts are dropped', () {
    expect(parseReminderDays(' 7, 30,x,0,400,1,7'), [30, 7, 1]);
    expect(formatReminderDays({1, 60, 15}), '60,15,1');
    expect(reminderChoices([45, 7]), [90, 60, 45, 30, 15, 7, 3, 1]);
    expect(parseRepeatDays(' 14 '), 14);
    expect(parseRepeatDays('0'), isNull);
    expect(parseRepeatDays('91'), isNull);
  });

  testWidgets('the admin picks days, adds another and saves both settings', (
    tester,
  ) async {
    final h = await _open(tester);
    expect(find.text('Renewal reminders'), findsOneWidget);
    expect(_picked(tester, '30 days'), isTrue);
    expect(_picked(tester, '60 days'), isFalse);
    expect(
      find.text(
        'Partners hear 30, 7, 1 days before the end, then every 7 days after.',
      ),
      findsOneWidget,
    );
    await tester.tap(_chip('60 days'));
    await tester.tap(_chip('1 day'));
    await tester.pump();
    await tester.tap(find.text('Other day'));
    await tester.pumpAndSettle();
    await tester.tap(inDialog(find.text('Add')));
    await tester.pump();
    expect(
      inDialog(find.text('Days before the end, 1 to 365')),
      findsNWidgets(2),
    );
    await tester.enterText(inDialog(find.byType(TextField)), '45');
    await tester.tap(inDialog(find.text('Add')));
    await tester.pumpAndSettle();
    expect(_picked(tester, '45 days'), isTrue);
    await tester.tap(find.text('Other day'));
    await tester.pumpAndSettle();
    await tester.tap(inDialog(find.text('Cancel')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('repeat-days')), '3');
    await tester.pump();
    h.http
      ..onPut(_days, (s) => s.reply(200, setting(reminderDaysKey, 'days', '')))
      ..onPut(
        _repeat,
        (s) => s.reply(200, setting(reminderRepeatKey, 'integer', '3')),
      );
    await _saveCard(tester, h);
    expect(h.bodyOf(_days), {'value': '60,45,30,7'});
    expect(h.bodyOf(_repeat), {'value': '3'});
    expect(find.text('Saved.'), findsOneWidget);
  });

  testWidgets('no day, too many days or a bad gap is refused before saving', (
    tester,
  ) async {
    final h = await _open(tester, settings: _settings(days: '7'));
    await tester.tap(_chip('7 days'));
    await tester.pump();
    expect(find.text('Pick at least one day.'), findsOneWidget);
    await _saveCard(tester, h);
    expect(find.text('Pick at least one day.'), findsNWidgets(2));
    for (final label in ['90 days', '60 days', '30 days', '15 days']) {
      await tester.tap(_chip(label));
    }
    for (final label in ['7 days', '3 days', '1 day']) {
      await tester.tap(_chip(label));
    }
    for (final day in ['2', '5']) {
      await tester.tap(find.text('Other day'));
      await tester.pumpAndSettle();
      await tester.enterText(inDialog(find.byType(TextField)), day);
      await tester.tap(inDialog(find.text('Add')));
      await tester.pumpAndSettle();
    }
    await _saveCard(tester, h);
    expect(find.text('Pick at most 8 days.'), findsOneWidget);
    await tester.tap(_chip('90 days'));
    await tester.enterText(find.byKey(const ValueKey('repeat-days')), '0');
    await tester.pump();
    await _saveCard(tester, h);
    expect(find.text('Use 1 to 90 days.'), findsOneWidget);
    expect(h.sent.where((o) => o.method == 'PUT'), isEmpty);
  });

  testWidgets('a refused save says why', (tester) async {
    final h = await _open(tester);
    h.http.onPut(_days, (s) => s.reply(422, apiError('SETTING_INVALID')));
    await _saveCard(tester, h);
    expect(find.text('This value does not fit the setting.'), findsOneWidget);
  });

  testWidgets('a reader sees the days but cannot change them', (tester) async {
    await _open(tester, permissions: const ['catalog:manage', 'settings:read']);
    expect(find.text('Renewal reminders'), findsOneWidget);
    expect(find.text('Other day'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(ReminderCard),
        matching: find.text('Save'),
      ),
      findsNothing,
    );
  });

  testWidgets('the card stays away without the settings or the permission', (
    tester,
  ) async {
    await _open(tester, settings: {'items': <Object?>[]});
    expect(find.text('Renewal reminders'), findsNothing);
    await _open(tester, permissions: const ['catalog:manage']);
    expect(find.text('Renewal reminders'), findsNothing);
  });
}
