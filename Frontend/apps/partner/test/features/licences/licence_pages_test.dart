import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_partner/app/app.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/features/enrolment/presentation/widgets/date_field.dart';
import 'package:pao_partner/features/licences/presentation/licence_form_page.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import '../job/job_fixtures.dart';
import '../jobs/fixtures.dart';
import '../profile/fixtures.dart';
import 'licence_fixtures.dart';

void main() {
  const path = '/v1/provider/licences';

  testWidgets('M31 lists each licence with its state and opens the form', (
    tester,
  ) async {
    tallScreen(tester);
    final h = await Harness.create();
    await h.signIn(tester);
    h.http
      ..onGet(
        '/v1/provider/verification',
        (s) => s.reply(200, verificationStatus()),
      )
      ..onGet(
        path,
        (s) => s.reply(200, {
          'items': [
            licenceJson(expired: true, expiresOn: '2026-09-01'),
            licenceJson(
              serviceId: serviceId,
              service: 'Electrician',
              name: 'Trade licence',
              requirement: 'optional',
              status: 'rejected',
              expiresOn: '2026-10-20',
              reason: 'Blurred.',
            ),
            licenceJson(name: 'Gas licence', status: 'pending'),
            licenceJson(
              name: 'Food licence',
              status: 'missing',
              expiresOn: null,
            ),
          ],
        }),
      );
    await h.pumpApp(tester, Routes.profilePage('documents'));
    expect(find.text('Licences'), findsOneWidget);
    expect(find.text('Expired'), findsWidgets);
    expect(find.text('Rejected'), findsWidgets);
    expect(find.text('Not added'), findsOneWidget);
    expect(find.textContaining('Required for Driver'), findsWidgets);
    expect(
      find.text(
        'Optional for Electrician\nExpires on 20 Oct 2026. Renew it soon.\n'
        'Blurred.',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Expired on 1 Sep 2026. You still get jobs'),
      findsOneWidget,
    );
    expect(find.textContaining('Valid until 14 Jan 2028'), findsOneWidget);
    await tester.tap(find.text('Food licence'));
    await h.settle(tester);
    expect(find.byType(LicenceFormPage), findsOneWidget);
    await tester.pageBack();
    await h.settle(tester);
    expect(find.text('Food licence'), findsOneWidget);
  });

  testWidgets('the home banner warns about an expired licence (M15c)', (
    tester,
  ) async {
    tallScreen(tester);
    final h = await Harness.create();
    await h.signIn(tester);
    h.http.onGet(
      path,
      (s) => s.reply(200, {
        'items': [licenceJson(expired: true)],
      }),
    );
    await h.pumpApp(tester);
    final text = find.textContaining('Your Driving licence has expired');
    expect(text, findsOneWidget);
    await tester.tap(text);
    await h.settle(tester);
    expect(find.byType(LicenceFormPage), findsOneWidget);
  });

  testWidgets('the home banner names the date of a licence expiring soon', (
    tester,
  ) async {
    tallScreen(tester);
    final h = await Harness.create();
    await h.signIn(tester);
    h.http.onGet(
      path,
      (s) => s.reply(200, {
        'items': [licenceJson(expiresOn: '2026-10-25')],
      }),
    );
    await h.pumpApp(tester);
    expect(
      find.textContaining('Your Driving licence expires on 25 Oct 2026'),
      findsOneWidget,
    );
  });

  group('M09b', () {
    Future<(Harness, FakeLicenceRepository)> open(
      WidgetTester tester, [
      FakeLicenceRepository? store,
    ]) async {
      tallScreen(tester);
      final h = await Harness.create();
      final repo = store ?? FakeLicenceRepository();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => TextButton(
              onPressed: () => context.push('/form'),
              child: const Text('open'),
            ),
            routes: [
              GoRoute(
                path: 'form',
                builder: (_, _) => LicenceFormPage(
                  services: h.services,
                  serviceId: licenceServiceId,
                  repository: repo,
                ),
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(
          theme: PaoTheme.light(),
          locale: const Locale('en'),
          supportedLocales: PaoLocales.all,
          localizationsDelegates: partnerDelegates,
          routerConfig: router,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return (h, repo);
    }

    void camera(Harness h, ImageSource source) => when(
      () => source == ImageSource.camera
          ? h.picker.pickImage(
              source: source,
              // The stub must name the argument PhotoSource passes to match it.
              // ignore: avoid_redundant_argument_values
              preferredCameraDevice: CameraDevice.rear,
            )
          : h.picker.pickImage(source: source),
    ).thenAnswer((_) async => XFile.fromData(tinyPng));

    testWidgets('a photo is read into the fields, which stay editable', (
      tester,
    ) async {
      final (h, repo) = await open(tester);
      h.reader.details = LicenceDetails(
        number: 'DK0123456L00001',
        expiresOn: DateTime(2030, 1, 14),
      );
      camera(h, ImageSource.camera);
      final send = find.widgetWithText(PaoButton, 'Send for review');
      expect(tester.widget<PaoButton>(send).onPressed, isNull);
      await tester.tap(find.text('Take photo'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('DK0123456L00001'), findsOneWidget);
      expect(find.text('Jan 14, 2030'), findsOneWidget);
      expect(find.textContaining('Filled in from the photo'), findsOneWidget);
      repo.uploads.single.complete('m1');
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'DK0123456L00002');
      await tester.pump();
      repo.saveError = const NetworkFailure();
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(repo.saved, isEmpty);
      expect(find.byType(LicenceFormPage), findsOneWidget);
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(repo.saved.single.$2.number, 'DK0123456L00002');
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('gallery photos, a failed upload, retry and remove', (
      tester,
    ) async {
      final (h, repo) = await open(tester);
      camera(h, ImageSource.gallery);
      await tester.tap(find.text('From gallery'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(find.textContaining('Filled in'), findsNothing);
      repo.uploads.single.completeError(const NetworkFailure());
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Upload failed. Tap to try again.'));
      await tester.pump();
      expect(repo.uploads, hasLength(2));
      repo.uploads.last.complete('m1');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove photo'));
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('a type that asks only for photos shows no number or date', (
      tester,
    ) async {
      final store = FakeLicenceRepository([
        licence(
          status: 'missing',
          number: null,
          expiresOn: null,
          asksNumber: false,
          asksExpiry: false,
        ),
      ]);
      final (h, repo) = await open(tester, store);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(DateField), findsNothing);
      camera(h, ImageSource.gallery);
      await tester.tap(find.text('From gallery'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      repo.uploads.single.complete('m1');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PaoButton, 'Send for review'));
      await tester.pumpAndSettle();
      final input = repo.saved.single.$2;
      expect((input.number, input.expiresOn), (null, null));
    });

    testWidgets('a service without a licence says so', (tester) async {
      await open(tester, FakeLicenceRepository([]));
      expect(
        find.text('This service no longer asks for a licence.'),
        findsOneWidget,
      );
    });
  });
}
