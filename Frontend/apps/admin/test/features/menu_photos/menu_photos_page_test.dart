import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/menu_photos/menu_photo_repository.dart';
import 'package:pao_admin/features/menu_photos/menu_photos_page.dart';

import '../../support/harness.dart';

const _list = '/v1/admin/menu-photos';
const _id = '7b0c5a1e-0000-4000-8000-000000000001';

Map<String, dynamic> photo({String status = 'pending', String? reason}) => {
  'id': _id,
  'providerId': '7b0c5a1e-0000-4000-8000-0000000000aa',
  'providerName': 'Ruma Kitchen',
  'status': status,
  'url': 'https://media.example/menu/1.webp',
  'rejectionReason': ?reason,
  'createdAt': '2026-12-01T10:00:00Z',
};

Future<Harness> _open(WidgetTester tester, {List<String>? permissions}) async {
  desktop(tester);
  final h = Harness.create();
  await h.signIn(tester, permissions: permissions);
  h.http.onGet(
    _list,
    (s) => s.reply(200, {
      'items': [photo()],
    }),
  );
  await h.pumpApp(tester, Routes.menuPhotos);
  return h;
}

void main() {
  testWidgets('the queue button opens pending menu photos', (tester) async {
    desktop(tester);
    final h = Harness.create();
    await h.signIn(tester);
    h.http
      ..onGet(
        '/v1/admin/verifications',
        (s) => s.reply(200, {'items': <Object>[]}),
      )
      ..onGet(
        _list,
        (s) => s.reply(200, {
          'items': [photo()],
        }),
      );
    await h.pumpApp(tester, Routes.verification);
    await tester.tap(find.text('Menu photos'));
    await h.settle(tester);
    expect(find.text('Ruma Kitchen'), findsOneWidget);
    expect(find.text('Uploaded 1 Dec 2026'), findsOneWidget);
    expect(find.text('Pending · 1'), findsOneWidget);
    expect(h.sent.last.queryParameters['status'].toString(), 'pending');
    await tester.tap(find.text('Verification queue'));
    await h.settle(tester);
    expect(find.text('Menu photos'), findsOneWidget);
  });

  testWidgets('approving a photo refreshes the list', (tester) async {
    final h = await _open(tester);
    h.http
      ..onPost(
        '$_list/$_id/approve',
        (s) => s.reply(200, photo(status: 'approved')),
      )
      ..onGet(_list, (s) => s.reply(200, {'items': <Object>[]}));
    await tester.tap(find.text('Approve'));
    await h.settle(tester);
    expect(h.sent.any((o) => o.path.endsWith('/approve')), isTrue);
    expect(find.text('No menu photos here'), findsOneWidget);
    expect(find.text('Pending · 0'), findsOneWidget);
  });

  testWidgets('rejecting asks for a reason; a conflict says so', (
    tester,
  ) async {
    final h = await _open(tester);
    await tester.tap(find.text('Reject'));
    await h.settle(tester);
    await tester.tap(find.text('Cancel'));
    await h.settle(tester);
    expect(h.sent.any((o) => o.method == 'POST'), isFalse);
    h.http.onPost(
      '$_list/$_id/reject',
      (s) => s.reply(409, {'code': 'ALREADY_DECIDED', 'message': 'x'}),
      data: {'reason': 'Blurry photo'},
    );
    await tester.tap(find.text('Reject'));
    await h.settle(tester);
    await tester.enterText(find.byType(TextField), 'Blurry photo');
    await tester.tap(find.widgetWithText(FilledButton, 'Reject').last);
    await h.settle(tester);
    final post = h.sent.lastWhere((o) => o.method == 'POST');
    expect(jsonDecode(post.data as String), {'reason': 'Blurry photo'});
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('other statuses show the reason and no buttons', (tester) async {
    final h = await _open(tester);
    h.http.onGet(
      _list,
      (s) => s.reply(200, {
        'items': [photo(status: 'rejected', reason: 'Blurry photo')],
      }),
    );
    await tester.tap(find.text('Not approved'));
    await h.settle(tester);
    expect(h.sent.last.queryParameters['status'].toString(), 'rejected');
    expect(find.text('Rejected: Blurry photo'), findsOneWidget);
    expect(find.text('Approve'), findsNothing);
  });

  testWidgets('a viewer without the permission cannot decide', (tester) async {
    await _open(tester, permissions: const []);
    expect(find.text('Ruma Kitchen'), findsOneWidget);
    expect(find.text('Approve'), findsNothing);
  });

  test('the API repository sends the reason', () async {
    final h = Harness.create();
    h.http.onPost(
      '$_list/$_id/reject',
      (s) => s.reply(200, photo(status: 'rejected', reason: 'Blurry photo')),
      data: {'reason': 'Blurry photo'},
    );
    final rejected = await ApiMenuPhotoRepository(h.services.api)
        .reject(_id, 'Blurry photo');
    expect(rejected.rejectionReason, 'Blurry photo');
  });

  test('the page defaults to network photos', () {
    final h = Harness.create();
    expect(
      MenuPhotosPage(
        repo: ApiMenuPhotoRepository(h.services.api),
        permissions: h.services.permissions,
      ).image,
      isNotNull,
    );
  });
}
