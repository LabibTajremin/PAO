import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/app/app.dart';
import 'package:pao_customer/app/routes.dart';
import 'package:pao_customer/features/auth/data/api_profile_setup_repository.dart';
import 'package:pao_customer/features/auth/domain/profile_setup_repository.dart';
import 'package:pao_customer/features/auth/presentation/profile_setup_cubit.dart';
import 'package:pao_customer/features/auth/presentation/profile_setup_page.dart';
import 'package:pao_customer/features/auth/presentation/selfie_review_page.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import 'profile_setup_flow.dart';

class _Repo implements ProfileSetupRepository {
  final saved = <(String, String, IdentityDraft?)>[];
  AppFailure? error;

  @override
  Future<void> save({
    required String name,
    required String language,
    Uint8List? photo,
    IdentityDraft? identity,
  }) async {
    if (error case final AppFailure e) throw e;
    saved.add((name, language, identity));
  }
}

class _Reader implements NidReader {
  @override
  Future<NidDetails> read(Uint8List front, Uint8List back) async =>
      NidDetails(name: 'Rina Akter', dateOfBirth: DateTime(1995, 3, 4));
}

const SetupText _text = (
  name: 'Rina',
  nid: '',
  email: '',
  present: 'Mirpur',
  permanent: '',
);

void main() {
  test('names, emails and NID numbers are checked', () {
    expect(
      [validName(' a '), validName('Rina'), validName('x' * 81)],
      [false, true, false],
    );
    expect(
      [validEmail(''), validEmail('a@b.co'), validEmail('a@b')],
      [true, true, false],
    );
    expect(
      [validNid(''), validNid('12345 67890'), validNid('123')],
      [true, true, false],
    );
  });

  test('the cubit reads the card, lists problems and saves', () async {
    final repo = _Repo();
    final cubit = ProfileSetupCubit(repo, _Reader())
      ..selfie(null)
      ..gender('female');
    await cubit.side(null, front: true);
    await cubit.save((
      name: 'R',
      nid: '1',
      email: 'x',
      present: '',
      permanent: '',
    ), 'en');
    expect(cubit.state.problems, {
      SetupProblem.selfie,
      SetupProblem.card,
      SetupProblem.name,
      SetupProblem.birth,
      SetupProblem.nid,
      SetupProblem.email,
    });
    cubit.selfie(tinyPng);
    await cubit.side(tinyPng, front: true);
    expect(cubit.state.read, isNull);
    await cubit.side(tinyPng, front: false);
    expect(cubit.state.read!.name, 'Rina Akter');
    cubit.birth(DateTime(1996));
    repo.error = const NetworkFailure();
    await cubit.save(_text, 'bn');
    expect(cubit.state.failure!.code, 'NETWORK');
    repo.error = null;
    await cubit.save(_text, 'bn');
    expect(cubit.state.done, isTrue);
    final (name, language, id) = repo.saved.single;
    expect(
      [name, language, id!.gender, id.dateOfBirth, id.presentAddress],
      ['Rina', 'bn', 'female', DateTime(1996), 'Mirpur'],
    );
  });

  test('the repository uploads every photo before saving', () async {
    final h = await Harness.create();
    final saved = <String>[];
    final purposes = <String>[];
    final repo = ApiProfileSetupRepository(
      h.services.api,
      onSaved: (p) => saved.add(p.name),
      uploader: MediaUploader(
        create: (f) async {
          purposes.add(f.purpose);
          return SignedUpload(mediaId: 'm${purposes.length}', url: 'u');
        },
        confirm: (_) async {},
        storage: _storage(),
      ),
    );
    h.http.onPut('/v1/customer/profile', (s) => s.reply(200, profile()));
    await repo.save(
      name: ' Nusrat Jahan ',
      language: 'bn',
      photo: tinyPng,
      identity: IdentityDraft(
        gender: 'female',
        dateOfBirth: DateTime(1995, 3, 4),
        selfie: tinyPng,
        front: tinyPng,
        back: tinyPng,
        email: ' n@pao.bd ',
        nidNumber: '12345 67890',
        presentAddress: ' Mirpur 10 ',
      ),
    );
    expect(purposes, ['avatar', 'selfie', 'nid_front', 'nid_back']);
    final body = h.bodyOf('/v1/customer/profile')! as Map;
    expect(
      [body['dateOfBirth'], body['email'], body['nidNumber'], body['gender']],
      ['1995-03-04', 'n@pao.bd', '1234567890', 'female'],
    );
    expect(body['presentAddress'], 'Mirpur 10');
    expect(body.containsKey('permanentAddress'), isFalse);
    expect(saved, ['Nusrat Jahan']);
  });

  testWidgets('a new account verifies itself, then sees upload errors', (
    tester,
  ) async {
    tall(tester);
    final h = await Harness.create();
    await h.signIn(tester, newAccount: true);
    await h.pumpApp(tester);
    expect(find.byType(ProfileSetupPage), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await h.settle(tester);
    expect(find.text('Take a live selfie to continue.'), findsOneWidget);
    expect(find.text('Photograph both sides of your NID.'), findsOneWidget);
    await takeSelfie(tester, h);
    await scanCard(tester, h);
    await tester.tap(find.text('Female'));
    h.http.onPost(
      '/v1/customer/uploads',
      (s) => s.reply(422, apiError('UPLOAD_INVALID')),
    );
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await h.settle(tester);
    expect(
      find.text('This file cannot be used. Try another photo.'),
      findsOneWidget,
    );
    expect((h.bodyOf('/v1/customer/uploads')! as Map)['purpose'], 'selfie');
  });

  testWidgets('a saved profile moves on to the location step', (tester) async {
    tall(tester);
    final h = await Harness.create();
    final repo = _Repo();
    await _pumpRouted(tester, h, repo);
    when(
      () => h.picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
      ),
    ).thenAnswer((_) async => null);
    await tester.tap(find.text('Take a live selfie'));
    await h.settle(tester);
    expect(find.byType(SelfieReviewPage), findsNothing);
    when(() => h.picker.pickImage(source: ImageSource.camera))
        .thenAnswer((_) async => null);
    await tester.tap(find.text('Front side'));
    await h.settle(tester);
    h.nid.details = const NidDetails();
    await takeSelfie(tester, h);
    await scanCard(tester, h, readable: false);
    await tester.tap(find.text('Male'));
    await tester.enterText(find.byType(TextField).first, 'Rina');
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await h.settle(tester);
    expect(repo.saved.single.$3!.gender, 'male');
    expect(find.text('location'), findsOneWidget);
  });
}

Future<void> _pumpRouted(WidgetTester tester, Harness h, _Repo repo) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) =>
            ProfileSetupPage(services: h.services, repository: repo),
      ),
      GoRoute(path: Routes.location, builder: (_, _) => const Text('location')),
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
  await h.settle(tester);
}

Dio _storage() {
  final dio = Dio();
  DioAdapter(dio: dio)
      .onPut('u', (s) => s.reply(200, null), data: Matchers.any);
  return dio;
}
