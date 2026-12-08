import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_partner/app/app.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/features/bazar/presentation/receipt_page.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import '../catering/catering_fakes.dart';
import '../job/job_fixtures.dart';
import '../jobs/fixtures.dart' show tinyPng;

const _job = '/v1/provider/jobs/b1';

Map<String, Object?> _job0(String status) => {
  ...booking(status: status),
  'serviceModel': 'shopping_list',
};

Map<String, Object?> _list({int? receipt}) => {
  'bookingId': 'b1',
  'items': [
    {'name': 'Rice', 'quantity': '5 kg'},
  ],
  'budgetPaisa': 200000,
  'listPhotoUrl': 'http://s3.test/list.jpg',
  'receiptPaisa': ?receipt,
  'receiptPhotoUrls': [if (receipt != null) 'http://s3.test/r1.jpg'],
};

Future<Harness> _open(
  WidgetTester tester,
  String status,
  void Function(Harness) mocks, [
  String part = 'live',
]) async {
  tallScreen(tester);
  final h = await Harness.create();
  await h.signIn(tester);
  h.http.onGet(_job, (s) => s.reply(200, _job0(status)));
  mocks(h);
  await h.pumpApp(tester, Routes.job('b1', part));
  await h.settle(tester);
  return h;
}

void main() {
  testWidgets('the shopper adds the bazar receipt from the live job', (
    tester,
  ) async {
    final h = await _open(
      tester,
      'in_progress',
      (h) => h.http.onGet('$_job/shopping-list', (s) => s.reply(200, _list())),
    );
    expect(find.text('Bazar list'), findsOneWidget);
    expect(find.text('Rice · 5 kg'), findsOneWidget);
    expect(find.text('Budget ৳2,000'), findsOneWidget);
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);

    await tester.ensureVisible(find.text('Add receipt'));
    await tester.tap(find.text('Add receipt'));
    await h.settle(tester);
    expect(find.byType(ReceiptPage), findsOneWidget);

    when(() => h.picker.pickImage(source: ImageSource.camera))
        .thenAnswer((_) async => XFile.fromData(tinyPng));
    h.http.onPost(
      '/v1/provider/uploads',
      (s) => s.reply(422, apiError('UPLOAD_INVALID')),
      data: Matchers.any,
    );
    await tester.enterText(find.byType(TextField), '2500');
    await tester.pump();
    expect(find.textContaining('up to the budget'), findsOneWidget);
    await tester.tap(find.text('Take photo'));
    await h.settle(tester);
    expect(find.byIcon(Icons.refresh_rounded), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await h.settle(tester);
    expect(find.text('Add receipt'), findsOneWidget);
  });

  testWidgets('a receipt already added shows its total', (tester) async {
    await _open(
      tester,
      'completed',
      (h) => h.http.onGet(
        '$_job/shopping-list',
        (s) => s.reply(200, _list(receipt: 185000)),
      ),
    );
    expect(find.text('Receipt ৳1,850 added'), findsOneWidget);
    expect(find.text('Add receipt'), findsNothing);
  });

  testWidgets('the receipt saves once a photo is up, then leaves', (
    tester,
  ) async {
    tallScreen(tester);
    final h = await Harness.create();
    final repo = FakeShoppingRepository()..receiptError = Exception('offline');
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('job')),
          routes: [
            GoRoute(
              path: 'r',
              builder: (_, _) => ReceiptPage(
                services: h.services,
                bookingId: 'b1',
                repository: repo,
              ),
            ),
          ],
        ),
      ],
    );
    when(() => h.picker.pickImage(source: ImageSource.gallery))
        .thenAnswer((_) async => XFile.fromData(tinyPng));
    await tester.pumpWidget(
      MaterialApp.router(
        theme: PaoTheme.light(),
        locale: const Locale('en'),
        supportedLocales: PaoLocales.all,
        localizationsDelegates: partnerDelegates,
        routerConfig: router,
      ),
    );
    unawaited(router.push('/r'));
    await h.settle(tester);
    await tester.enterText(find.byType(TextField), '1850');
    await tester.tap(find.text('From gallery'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    repo.uploads.single.complete('r1');
    await h.settle(tester);
    final save = find.widgetWithText(PaoButton, 'Save receipt');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await h.settle(tester);
    expect(find.byType(ReceiptPage), findsOneWidget);
    await tester.tap(save);
    await h.settle(tester);
    expect(find.text('job'), findsOneWidget);
    expect(repo.receipts.single.amountPaisa, 185000);
  });

  testWidgets('a list that cannot load leaves the job as it is', (
    tester,
  ) async {
    await _open(
      tester,
      'accepted',
      (h) => h.http.onGet(
        '$_job/shopping-list',
        (s) => s.reply(404, apiError('X')),
      ),
    );
    expect(find.text('Bazar list'), findsNothing);
    expect(find.text('PAO-104233'), findsWidgets);
  });

  testWidgets('the receipt page retries a list that failed', (tester) async {
    await _open(
      tester,
      'in_progress',
      (h) => h.http.onGet(
        '$_job/shopping-list',
        (s) => s.reply(500, apiError('X')),
      ),
      'receipt',
    );
    expect(find.text('Save receipt'), findsNothing);
  });
}
