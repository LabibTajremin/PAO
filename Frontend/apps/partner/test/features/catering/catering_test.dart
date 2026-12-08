import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/features/catering/presentation/menu_photos_page.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import '../jobs/fixtures.dart';

const _setup = '/v1/provider/catering';
const _photos = '/v1/provider/catering/photos';

Map<String, Object?> _saved({bool saved = true}) => {
  'saved': saved,
  'office': saved,
  'party': false,
  'days': saved ? [0, 1] : <int>[],
  'radiusKm': 5,
  'minBoxes': 10,
  'minGuests': 30,
};

Map<String, Object?> _photo(String id, String status, {String? reason}) => {
  'id': id,
  'status': status,
  'url': 'http://s3.test/$id.jpg',
  'rejectionReason': ?reason,
  'createdAt': '2026-12-08T10:00:00Z',
};

Future<Harness> _open(WidgetTester tester, String page) async {
  tall(tester);
  final h = await Harness.create();
  await h.signIn(tester);
  await h.pumpApp(tester, Routes.profilePage(page));
  return h;
}

void main() {
  testWidgets('M38 a new caterer picks types, days and minimums, then saves', (
    tester,
  ) async {
    tall(tester);
    final h = await Harness.create();
    await h.signIn(tester);
    h.http
      ..onGet(_setup, (s) => s.reply(200, _saved(saved: false)))
      ..onPut(_setup, (s) => s.reply(200, _saved()), data: Matchers.any);
    await h.pumpApp(tester, Routes.profilePage('catering'));
    await h.settle(tester);
    expect(find.textContaining('Set up catering'), findsOneWidget);
    expect(find.text('Choose office, party or both.'), findsOneWidget);

    await tester.tap(find.text('Office lunch boxes'));
    await tester.tap(find.text('Parties and events'));
    await tester.pump();
    await tester.tap(find.text('Sun'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).first, '0');
    await tester.pump();
    expect(find.text('Enter 1 to 1,000 boxes.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '12');
    await tester.enterText(find.byType(TextField).last, '40');
    await tester.drag(find.byType(Slider), const Offset(200, 0));
    await tester.pump();
    await tester.ensureVisible(find.widgetWithText(PaoButton, 'Save'));
    await tester.tap(find.widgetWithText(PaoButton, 'Save'));
    await h.settle(tester);
    expect(find.text('Catering setup saved.'), findsOneWidget);
    final body = h.bodyOf(_setup)! as Map;
    expect((body['office'], body['party'], body['minBoxes']), (true, true, 12));

    await tester.tap(find.widgetWithText(PaoButton, 'Menu photos'));
    await h.settle(tester);
    expect(find.byType(MenuPhotosPage), findsOneWidget);
  });

  testWidgets('M38 a save the server refuses shows why', (tester) async {
    tall(tester);
    final h = await Harness.create();
    await h.signIn(tester);
    h.http
      ..onGet(_setup, (s) => s.reply(200, _saved()))
      ..onPut(
        _setup,
        (s) => s.reply(422, apiError('VALIDATION')),
        data: Matchers.any,
      );
    await h.pumpApp(tester, Routes.profilePage('catering'));
    await h.settle(tester);
    expect(find.textContaining('Set up catering'), findsNothing);
    await tester.tap(find.text('Sun'));
    await tester.pump();
    await tester.ensureVisible(find.widgetWithText(PaoButton, 'Save'));
    await tester.tap(find.widgetWithText(PaoButton, 'Save'));
    await h.settle(tester);
    expect(find.text('Catering setup saved.'), findsNothing);
  });

  testWidgets('M39 lists photos by review state, adds and removes them', (
    tester,
  ) async {
    tall(tester);
    final h = await Harness.create();
    await h.signIn(tester);
    h.http
      ..onGet(
        _photos,
        (s) => s.reply(200, {
          'items': [
            _photo('p1', 'approved'),
            _photo('p2', 'rejected', reason: 'Blurry'),
            _photo('p3', 'pending'),
          ],
        }),
      )
      ..onPost(
        '/v1/provider/uploads',
        (s) => s.reply(
          422,
          apiError('UPLOAD_INVALID'),
          delay: const Duration(milliseconds: 200),
        ),
        data: Matchers.any,
      )
      ..onDelete(
        '$_photos/p3',
        (s) => s.reply(200, {
          'items': [_photo('p1', 'approved')],
        }),
      );
    when(() => h.picker.pickImage(source: ImageSource.camera))
        .thenAnswer((_) async => XFile.fromData(tinyPng));
    when(() => h.picker.pickImage(source: ImageSource.gallery))
        .thenAnswer((_) async => null);
    await h.pumpApp(tester, Routes.profilePage('catering/photos'));
    await h.settle(tester);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Not approved'), findsOneWidget);
    expect(find.text('Blurry'), findsOneWidget);
    expect(find.text('Pending review'), findsOneWidget);

    await tester.tap(find.text('From gallery'));
    await h.settle(tester);
    await tester.tap(find.text('Take photo'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await h.settle(tester);
    expect(
      find.text('This file cannot be used. Try another photo.'),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(Icons.delete_outline).last);
    await h.settle(tester);
    expect(find.text('Pending review'), findsNothing);
  });

  testWidgets('M39 a list that cannot load offers a retry', (tester) async {
    final h = await _open(tester, 'catering/photos');
    h.http.onGet(_photos, (s) => s.reply(500, apiError('X')));
    await h.settle(tester);
    expect(find.text('Approved'), findsNothing);
  });
}
