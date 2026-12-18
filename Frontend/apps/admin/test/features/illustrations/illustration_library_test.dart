import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import '../catalog/fixtures.dart';

Future<Harness> _open(WidgetTester tester) async {
  desktop(tester);
  final h = Harness.create();
  await h.signIn(tester);
  h.http.onGet(catalogPath, (s) => s.reply(200, tree()));
  await h.pumpApp(tester, Routes.catalog);
  await tester.tap(find.text('Illustrations'));
  await h.settle(tester);
  return h;
}

void main() {
  testWidgets('the library counts each illustration and opens its users', (
    tester,
  ) async {
    await _open(tester);
    final library = 'Library (${paoServicePaintings.length})';
    expect(find.text('Catalog (5)'), findsOneWidget);
    await tester.tap(find.text(library));
    await tester.pumpAndSettle();
    expect(find.text('Socket repair'), findsNothing);
    expect(find.text('ceiling-fan'), findsOneWidget);
    expect(find.text('Used by 1 item'), findsWidgets);
    expect(find.text('Not used yet'), findsWidgets);
    await tester.tap(find.text('ceiling-fan'));
    await tester.pumpAndSettle();
    expect(find.text('Ceiling fan installation'), findsOneWidget);
    expect(find.text('Socket repair'), findsNothing);
  });

  testWidgets('the level filter narrows the catalog and resets', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.text('All levels'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Category').last);
    await tester.pumpAndSettle();
    expect(find.text('Electrical'), findsOneWidget);
    expect(find.text('Electrician'), findsNothing);
    await tester.tap(find.text('Category').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('All levels').last);
    await tester.pumpAndSettle();
    expect(find.text('Electrician'), findsOneWidget);
    expect(find.text('Socket repair'), findsOneWidget);
  });
}
