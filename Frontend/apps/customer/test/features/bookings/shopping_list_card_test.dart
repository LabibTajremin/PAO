import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_customer/app/routes.dart';

import '../../support/harness.dart';
import '../booking/booking_fixtures.dart' as fx;

const _path = '/v1/customer/bookings/b1';

Map<String, Object?> _list({int? receipt}) => {
  'bookingId': 'b1',
  'items': [
    {'name': 'Rui fish', 'quantity': '1 kg'},
    {'name': 'Rice', 'quantity': '5 kg'},
  ],
  'budgetPaisa': 200000,
  'listPhotoUrl': 'http://s3.test/list.jpg',
  'receiptPaisa': ?receipt,
  'receiptPhotoUrls': [if (receipt != null) 'http://s3.test/r1.jpg'],
};

Future<Harness> _open(WidgetTester tester, Map<String, Object?> json) async {
  tall(tester);
  final h = await Harness.create();
  await h.signIn(tester);
  h.http
    ..onGet(_path, (s) => s.reply(200, fx.booking(model: 'shopping_list')))
    ..onGet('$_path/shopping-list', (s) => s.reply(200, json));
  await h.pumpApp(tester, Routes.booking('b1'));
  await h.settle(tester);
  return h;
}

void main() {
  testWidgets('C71 the booking shows the list and the budget', (tester) async {
    await _open(tester, _list());
    expect(find.text('Bazar list'), findsOneWidget);
    expect(find.text('Rui fish · 1 kg'), findsOneWidget);
    expect(find.text('Budget ৳2,000'), findsOneWidget);
    expect(find.text('Your list photo'), findsOneWidget);
    expect(find.textContaining('adds the receipt'), findsOneWidget);
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
  });

  testWidgets('C71 the shopper receipt shows with its photos', (tester) async {
    await _open(tester, _list(receipt: 185000));
    expect(find.text('Receipt ৳1,850'), findsOneWidget);
    expect(find.text('Receipt photos'), findsOneWidget);
  });

  testWidgets('a list that cannot load leaves the booking as it is', (
    tester,
  ) async {
    tall(tester);
    final h = await Harness.create();
    await h.signIn(tester);
    h.http
      ..onGet(_path, (s) => s.reply(200, fx.booking(model: 'shopping_list')))
      ..onGet('$_path/shopping-list', (s) => s.reply(404, apiError('X')));
    await h.pumpApp(tester, Routes.booking('b1'));
    await h.settle(tester);
    expect(find.text('Bazar list'), findsNothing);
    expect(find.text('PAO-104233'), findsOneWidget);
  });
}
