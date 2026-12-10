import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pao_customer/app/app.dart';
import 'package:pao_customer/features/booking/presentation/setup_page.dart';
import 'package:pao_customer/shared/booking_draft.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import 'bazar_fakes.dart';

Future<(Harness, FakeBazarRepository)> _open(WidgetTester tester) async {
  tall(tester);
  final h = await Harness.create();
  final repo = FakeBazarRepository();
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => SetupPage(
          services: h.services,
          repository: repo,
          draft: const BookingDraft(
            serviceId: 's1',
            items: {'x1': 1},
            providerId: 'p1',
          ),
        ),
      ),
      GoRoute(
        path: '/bookings/:id/waiting',
        builder: (_, _) => const Text('waiting'),
      ),
    ],
  );
  await tester.pumpWidget(
    MaterialApp.router(
      theme: PaoTheme.light(),
      locale: const Locale('en'),
      supportedLocales: PaoLocales.all,
      localizationsDelegates: customerDelegates,
      routerConfig: router,
    ),
  );
  await tester.pumpAndSettle();
  return (h, repo);
}

void _photos(Harness h) {
  when(
    () => h.picker.pickImage(
      source: ImageSource.camera,
      // The stub must name the argument PhotoSource passes to match it.
      // ignore: avoid_redundant_argument_values
      preferredCameraDevice: CameraDevice.rear,
    ),
  ).thenAnswer((_) async => XFile.fromData(tinyPng));
  when(() => h.picker.pickImage(source: ImageSource.gallery))
      .thenAnswer((_) async => XFile.fromData(tinyPng));
}

Future<void> _upload(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

void main() {
  testWidgets('C71 writes a Bazar list with a budget and a photo', (
    tester,
  ) async {
    final (h, repo) = await _open(tester);
    _photos(h);
    final fields = find.byType(TextField);
    final confirm = find.widgetWithText(PaoButton, 'Confirm booking · ৳500');
    expect(find.text('Your bazar list'), findsOneWidget);
    expect(find.text('Add at least one item.'), findsOneWidget);
    expect(tester.widget<PaoButton>(confirm).onPressed, isNull);

    await tester.tap(find.byTooltip('Add item'));
    await tester.pump();
    expect(find.text('Add at least one item.'), findsOneWidget);
    await tester.enterText(fields.at(0), 'Rice');
    await tester.enterText(fields.at(1), '5 kg');
    await tester.tap(find.byTooltip('Add item'));
    await tester.pump();
    expect(find.text('1 of 40 items'), findsOneWidget);
    expect(find.text('5 kg'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove Rice'));
    await tester.pump();
    await tester.enterText(fields.at(0), 'Rui fish');
    await tester.tap(find.byTooltip('Add item'));
    await tester.pump();

    await tester.enterText(fields.at(2), '50');
    await tester.pump();
    expect(find.text('Enter a budget from ৳100 to ৳50,000.'), findsOneWidget);
    await tester.enterText(fields.at(2), '2000');
    await tester.pump();
    expect(find.textContaining('up to ৳2,000'), findsOneWidget);

    await tester.tap(find.text('Take photo'));
    await _upload(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<PaoButton>(confirm).onPressed, isNull);
    repo.uploads.single.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Upload failed. Tap to try again.'));
    await tester.pump();
    repo.uploads.last.complete('m1');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await tester.tap(find.byTooltip('Remove photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose photo'));
    await _upload(tester);
    repo.uploads.last.complete('m2');
    await tester.pumpAndSettle();

    await tester.tap(confirm);
    await tester.pumpAndSettle();
    final order = repo.orders.single;
    expect(order.list.items.single.quantity, '1');
    expect((order.list.budgetPaisa, order.list.listMediaId), (200000, 'm2'));
    expect(find.text('waiting'), findsOneWidget);
  });
}
