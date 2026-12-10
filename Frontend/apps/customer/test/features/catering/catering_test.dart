import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_customer/features/delivery/presentation/order_page.dart';
import 'package:pao_customer/features/location/presentation/address_page.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import '../booking/booking_fixtures.dart';
import '../delivery/delivery_fixtures.dart';

const _list = '/v1/customer/caterers';
const _search = '/services/s1/caterers?service=s1&items=x1:2&delivery=1';

Map<String, Object?> _card(String id, String name, {String? photo}) => {
  'id': id,
  'name': name,
  'rating': 4.6,
  'ratingCount': 12,
  'office': true,
  'party': true,
  'days': [0, 1, 2, 3, 4, 5, 6],
  'radiusKm': 5,
  'distanceM': 1200,
  'photoUrl': ?photo,
};

Future<Harness> _open(
  WidgetTester tester, {
  String location = _search,
  bool withAddress = true,
  List<String> photos = const ['http://s3.test/menu.jpg'],
}) async {
  tall(tester);
  final h = await Harness.create();
  await h.signIn(tester);
  h.http
    ..onGet('/v1/customer/services/s1', (s) => s.reply(200, scheduledService()))
    ..onGet('/v1/customer/providers/p1', (s) => s.reply(200, providerProfile))
    ..onGet(
      '/v1/customer/addresses',
      (s) => s.reply(200, {
        'items': [if (withAddress) address('a1', isDefault: true)],
      }),
    )
    ..onGet(
      _list,
      (s) => s.replyCallback(200, (o) {
        final q = o.queryParameters;
        if (q['day'] == 3) return {'items': <Object?>[]};
        final party = '${q['type']}'.contains('party');
        return {
          'items': [
            _card('p1', party ? 'Party Kitchen' : 'Office Lunch', photo: 'x'),
          ],
        };
      }),
    )
    ..onGet(
      '$_list/p1',
      (s) => s.reply(200, {
        'card': _card('p1', 'Office Lunch'),
        'minBoxes': 10,
        'minGuests': 30,
        'photoUrls': photos,
      }),
    );
  await h.pumpApp(tester, location);
  await h.settle(tester);
  return h;
}

void main() {
  testWidgets('C72 finds caterers by type and day; C73 orders from one', (
    tester,
  ) async {
    final h = await _open(tester);
    expect(find.text('Find a caterer'), findsOneWidget);
    expect(find.text('Office Lunch'), findsOneWidget);
    expect(find.textContaining('From'), findsOneWidget);

    await tester.tap(find.text('Party'));
    await h.settle(tester);
    expect(find.text('Party Kitchen'), findsOneWidget);

    await tester.ensureVisible(find.text('Wed'));
    await tester.tap(find.text('Wed'));
    await h.settle(tester);
    expect(find.text('No caterer reaches you yet'), findsOneWidget);
    await tester.ensureVisible(find.text('Any day'));
    await tester.tap(find.text('Any day'));
    await h.settle(tester);

    await tester.tap(find.text('Party Kitchen'));
    await h.settle(tester);
    expect(find.text('Cooks on every day'), findsOneWidget);
    expect(find.text('Delivers within 5 km'), findsOneWidget);
    expect(find.text('Office orders from 10 boxes'), findsOneWidget);
    expect(find.text('Parties from 30 guests'), findsOneWidget);
    expect(find.text('Menu photos'), findsOneWidget);
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);

    await tester.tap(find.widgetWithText(PaoButton, 'Order'));
    await h.settle(tester);
    expect(find.byType(OrderPage), findsOneWidget);
  });

  testWidgets('a service page for catering opens the caterer search', (
    tester,
  ) async {
    final h = await _open(tester, location: '/services/s1?sub=x1');
    await tester.tap(find.text('See providers'));
    await h.settle(tester);
    expect(find.text('Find a caterer'), findsOneWidget);
  });

  testWidgets('without an address the search asks for one', (tester) async {
    final h = await _open(tester, withAddress: false);
    await tester.tap(find.text('Add a new address'));
    await h.settle(tester);
    expect(find.byType(AddressPage), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await h.settle(tester);
    expect(find.text('Add a new address'), findsOneWidget);
  });

  testWidgets('C73 a caterer without approved photos says so', (tester) async {
    await _open(tester, location: '/caterers/p1?service=s1', photos: []);
    expect(find.text('No menu photos yet.'), findsOneWidget);
  });
}
