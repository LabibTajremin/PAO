import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/illustrations/presentation/illustrations_page.dart';

import '../../support/harness.dart';
import '../catalog/fixtures.dart';

const _icons = '$catalogPath/icons';
const _subPath = '$catalogPath/sub-services/$subId';
const _servicePath = '$catalogPath/services/$serviceId';
const _painting =
    'https://cdn.example/catalog-icons/0123456789abcdef0123456789abcdef.webp';
const _categoryPath = '$catalogPath/categories/$categoryId';

Future<Harness> _open(WidgetTester tester, {int status = 200}) async {
  desktop(tester);
  final h = Harness.create();
  await h.signIn(tester);
  h.http
    ..onGet(catalogPath, (s) => s.reply(200, tree()))
    ..onGet(
      _icons,
      (s) => s.reply(200, {
        'keys': ['fan-repair', 'electrician'],
      }),
    );
  await h.pumpApp(tester, Routes.catalog);
  if (status != 200) {
    h.http.onGet(catalogPath, (s) => s.reply(status, apiError('INTERNAL')));
  }
  await tester.tap(find.text('Illustrations'));
  await h.settle(tester);
  return h;
}

Future<void> _choose(WidgetTester tester, Harness h, String key) async {
  await tester.tap(find.text('Choose illustration'));
  await h.settle(tester);
  await tester.tap(find.text(key));
  await h.settle(tester);
}

Future<void> _publish(WidgetTester tester, Harness h) async {
  await tester.tap(find.text('Save & publish'));
  await h.settle(tester);
}

void main() {
  testWidgets('every item is listed and searchable, with a hint first', (
    tester,
  ) async {
    await _open(tester);
    expect(find.byType(IllustrationsPage), findsOneWidget);
    expect(
      find.text('Pick a row to see its illustration and change it.'),
      findsOneWidget,
    );
    for (final name in ['Electrical', 'Electrician', 'Socket repair']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Sub-service · ceiling-fan'), findsOneWidget);
    expect(find.text('Sub-service · bolt'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'socket');
    await tester.pumpAndSettle();
    expect(find.text('Electrician'), findsNothing);
    expect(find.text('Socket repair'), findsOneWidget);
    expect(find.text('Nothing matches your search'), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'zzqx');
    await tester.pumpAndSettle();
    expect(find.text('Nothing matches your search'), findsOneWidget);
  });

  testWidgets('a sub-service pick is previewed, cancelled, then published', (
    tester,
  ) async {
    final h = await _open(tester);
    await tester.tap(find.text('Ceiling fan installation'));
    await h.settle(tester);
    expect(find.text('Editing'), findsOneWidget);
    expect(find.text('Customer app preview'), findsOneWidget);
    expect(find.text('Preview · not live yet'), findsNothing);

    await tester.tap(find.text('Choose illustration'));
    await h.settle(tester);
    Navigator.of(tester.element(find.byType(Dialog))).pop();
    await h.settle(tester);
    expect(find.text('Preview · not live yet'), findsNothing);

    await _choose(tester, h, 'fan-repair');
    expect(find.text('Preview · not live yet'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await h.settle(tester);
    expect(find.text('Preview · not live yet'), findsNothing);

    await _choose(tester, h, 'fan-repair');
    h.http.onPut(
      _subPath,
      (s) => s.reply(200, subService(icon: 'fan-repair')),
      data: Matchers.any,
    );
    await _publish(tester, h);
    expect(find.text('Illustration published'), findsOneWidget);
    expect(h.bodyOf(_subPath), containsPair('iconKey', 'fan-repair'));
    expect(find.text('Preview · not live yet'), findsNothing);
  });

  testWidgets(
    'a refused category save shows why; a service save goes through',
    (tester) async {
      final h = await _open(tester);
      await tester.tap(find.text('Electrical'));
      await h.settle(tester);
      await _choose(tester, h, 'electrician');
      h.http.onPut(
        _categoryPath,
        (s) => s.reply(409, apiError('CONFLICT')),
        data: Matchers.any,
      );
      await _publish(tester, h);
      expect(find.text('Illustration published'), findsNothing);
      expect(find.text('Preview · not live yet'), findsOneWidget);
      expect(h.bodyOf(_categoryPath), containsPair('iconKey', 'electrician'));

      await tester.tap(find.text('Electrician'));
      await h.settle(tester);
      await _choose(tester, h, 'electrician');
      h.http.onPut(
        _servicePath,
        (s) => s.reply(200, service()),
        data: Matchers.any,
      );
      await _publish(tester, h);
      expect(find.text('Illustration published'), findsOneWidget);
      expect(h.bodyOf(_servicePath), containsPair('iconKey', 'electrician'));
    },
  );

  testWidgets('a linked painting keeps the old key as its fallback', (
    tester,
  ) async {
    final h = await _open(tester);
    await tester.tap(find.text('Socket repair'));
    await h.settle(tester);
    await tester.tap(find.text('Choose illustration'));
    await h.settle(tester);
    await tester.tap(find.text('From link'));
    await h.settle(tester);
    h.http.onPost(
      '$_icons/from-link',
      (s) => s.reply(201, {'iconUrl': _painting, 'contentType': 'image/webp'}),
      data: Matchers.any,
    );
    await tester.enterText(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      ),
      'https://example.com/socket.webp',
    );
    await tester.tap(find.text('Add'));
    await h.settle(tester);
    const other = 'a0000000-0000-4000-8000-000000000002';
    h.http.onPut(
      '$catalogPath/sub-services/$other',
      (s) => s.reply(200, subService(id: other)),
      data: Matchers.any,
    );
    await _publish(tester, h);
    expect(
      h.bodyOf('$catalogPath/sub-services/$other'),
      allOf(
        containsPair('iconKey', 'bolt'),
        containsPair('iconUrl', _painting),
      ),
    );
  });

  testWidgets('a failed load can be retried', (tester) async {
    final h = await _open(tester, status: 500);
    expect(find.text('Try again'), findsOneWidget);
    h.http.onGet(catalogPath, (s) => s.reply(200, tree()));
    await tester.tap(find.text('Try again'));
    await h.settle(tester);
    expect(find.text('Electrician'), findsOneWidget);
  });
}
