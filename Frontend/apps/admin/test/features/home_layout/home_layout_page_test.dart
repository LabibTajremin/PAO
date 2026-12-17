import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/home_layout/presentation/home_layout_page.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import '../catalog/fixtures.dart';

const _customer = '/v1/admin/home/layout/customer';
const _partner = '/v1/admin/home/layout/partner';

Map<String, Object?> _item(String key, {bool visible = true, Object? badge}) =>
    {'key': key, 'visible': visible, 'badge': ?badge};

/// The service, a service unpublished since the save, five more to overflow
/// the seven places, and one hidden.
final List<Map<String, Object?>> _customerItems = [
  _item(serviceId, badge: {'kind': 'promo'}),
  _item('gone', badge: {'kind': 'custom', 'text': named('Eid')}),
  for (var i = 3; i <= 8; i++) _item('k$i'),
  _item('k9', visible: false),
];

const _partnerKeys = [
  'earnings',
  'jobs',
  'documents',
  'schedule',
  'ratings',
  'training',
  'help',
  'odd',
];

Future<Harness> _open(WidgetTester tester, {int status = 200}) async {
  desktop(tester);
  final h = Harness.create();
  await h.signIn(tester);
  h.http
    ..onGet(catalogPath, (s) => s.reply(200, tree()))
    ..onGet(_customer, (s) => s.reply(status, {'items': _customerItems}));
  await h.pumpApp(tester, Routes.catalog);
  await tester.tap(find.text('Home layout'));
  await h.settle(tester);
  return h;
}

Finder _rowOf(String title) =>
    find.ancestor(of: find.text(title).first, matching: find.byType(PaoCard));

Future<void> _badge(
  WidgetTester tester,
  Harness h,
  String row,
  String pick,
) async {
  await tester.tap(
    find.descendant(
      of: _rowOf(row),
      matching: find.byWidgetPredicate((w) => w is DropdownButton),
    ),
  );
  await h.settle(tester);
  await tester.tap(find.text(pick).last);
  await h.settle(tester);
}

void main() {
  testWidgets('the layout loads with places, badges and a live preview', (
    tester,
  ) async {
    await _open(tester);
    expect(find.byType(HomeLayoutPage), findsOneWidget);
    expect(find.text('Live'), findsOneWidget);
    expect(find.text('Place 1'), findsOneWidget);
    expect(find.text('Only the first 7 fit'), findsOneWidget);
    expect(find.text('Hidden'), findsOneWidget);
    expect(find.text('Promo'), findsWidgets);
    expect(find.text('Eid'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.byIcon(Icons.hide_source_outlined), findsWidgets);
  });

  testWidgets('admins reorder, switch and badge tiles, then save', (
    tester,
  ) async {
    final h = await _open(tester);
    final save = find.widgetWithText(PaoButton, 'Save');
    expect(tester.widget<PaoButton>(save).onPressed, isNull);
    tester
        .widget<ReorderableListView>(find.byType(ReorderableListView))
        .onReorderItem!(1, 0);
    await h.settle(tester);
    await tester.tap(find.byType(Switch).last);
    await h.settle(tester);
    expect(find.text('Hidden'), findsNothing);
    await _badge(tester, h, 'Electrician', 'Most booked');
    await _badge(tester, h, 'k3', 'NEW');
    await _badge(tester, h, 'k4', 'No badge');
    await _badge(tester, h, 'k5', 'Own text');
    await tester.tap(find.text('Save').last);
    await h.settle(tester);
    expect(find.text('Fill this in.'), findsNWidgets(2));
    await tester.enterText(find.byType(TextField).at(0), 'Hot');
    await tester.enterText(find.byType(TextField).at(1), 'গরম');
    await tester.tap(find.text('Save').last);
    await h.settle(tester);
    expect(find.text('Hot'), findsOneWidget);
    await _badge(tester, h, 'k6', 'Own text');
    await tester.tap(find.text('Cancel'));
    await h.settle(tester);
    h.http.onPut(_customer, (s) => s.reply(422, apiError('VALIDATION_FAILED')));
    await tester.tap(save);
    await h.settle(tester);
    final sent = h.bodyOf(_customer)! as Map;
    final items = (sent['items'] as List).cast<Map<String, Object?>>();
    expect(items.first['key'], 'gone');
    expect(items[1]['badge'], {'kind': 'most_booked'});
    expect(items[4]['badge'], {
      'kind': 'custom',
      'text': {'en': 'Hot', 'bn': 'গরম'},
    });
    expect(items.last['visible'], isTrue);
    expect(find.text('Please check the highlighted fields.'), findsOneWidget);
    expect(tester.widget<PaoButton>(save).onPressed, isNotNull);
    h.http.onPut(_customer, (s) => s.reply(200, {'items': items}));
    await tester.tap(save);
    await h.settle(tester);
    expect(find.text('Home layout saved'), findsOneWidget);
    expect(tester.widget<PaoButton>(save).onPressed, isNull);
  });

  testWidgets('admins write a tile title and line every app shows', (
    tester,
  ) async {
    final h = await _open(tester);
    Future<void> edit() async {
      await tester.tap(
        find.descendant(
          of: _rowOf('Electrician'),
          matching: find.byIcon(Icons.edit_note),
        ),
      );
      await h.settle(tester);
    }

    Future<void> save() async {
      await tester.tap(find.text('Save').last);
      await h.settle(tester);
    }

    Finder field(int i) => find.byType(TextField).at(i);
    await edit();
    expect(find.text('Tile text'), findsOneWidget);
    await tester.enterText(field(0), 'Wiring pro');
    await tester.enterText(field(2), 'x' * 61);
    await tester.enterText(field(3), 'ফ্যান');
    await save();
    expect(find.text('Fill this in.'), findsOneWidget);
    expect(find.text('Keep it to 60 characters or fewer.'), findsOneWidget);
    await tester.enterText(field(1), 'ওয়্যারিং প্রো');
    await tester.enterText(field(2), 'Fans and lights');
    await save();
    expect(find.text('Wiring pro'), findsWidgets);
    expect(find.text('Fans and lights'), findsOneWidget);
    await _badge(tester, h, 'Wiring pro', 'NEW');
    h.http.onPut(_customer, (s) => s.reply(200, {'items': _customerItems}));
    await tester.tap(find.widgetWithText(PaoButton, 'Save'));
    await h.settle(tester);
    final sent = h.bodyOf(_customer)! as Map;
    final first = (sent['items'] as List).first as Map;
    expect(first['title'], {'en': 'Wiring pro', 'bn': 'ওয়্যারিং প্রো'});
    expect(first['subtitle'], {'en': 'Fans and lights', 'bn': 'ফ্যান'});
    expect(first['badge'], {'kind': 'new'});
    await edit();
    for (var i = 0; i < 4; i++) {
      await tester.enterText(field(i), '');
    }
    await save();
    expect(find.text('Wiring pro'), findsNothing);
    expect(find.text('Electrician'), findsWidgets);
  });

  testWidgets('the partner app shows its own tiles', (tester) async {
    final h = await _open(tester);
    h.http.onGet(
      _partner,
      (s) => s.reply(200, {
        'items': [for (final k in _partnerKeys) _item(k)],
      }),
    );
    await tester.tap(find.text('Partner app'));
    await h.settle(tester);
    for (final name in [
      'Earnings',
      'Job requests',
      'Licences',
      'Schedule',
      'Ratings',
      'Training',
      'Help',
      'odd',
    ]) {
      expect(find.text(name), findsWidgets);
    }
  });

  testWidgets('a failed load can be retried', (tester) async {
    final h = await _open(tester, status: 500);
    expect(find.text('Try again'), findsOneWidget);
    h.http.onGet(_customer, (s) => s.reply(200, {'items': _customerItems}));
    await tester.tap(find.text('Try again'));
    await h.settle(tester);
    expect(find.text('Live'), findsOneWidget);
  });
}
