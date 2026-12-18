import 'package:flutter_test/flutter_test.dart';
import 'package:pao_customer/features/home/presentation/category_grid.dart';
import 'package:pao_customer/features/home/presentation/service_bento.dart';
import 'package:pao_customer/features/home/presentation/services_page.dart';
import 'package:pao_customer/features/service/presentation/service_page.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import '../location/fixtures.dart';
import '../service/fixtures.dart';

Future<Harness> _start(WidgetTester tester, List<Object?> tiles) async {
  tall(tester);
  final h = await Harness.create();
  await h.signIn(tester);
  h.http
    ..onGet(
      '/v1/customer/addresses',
      (s) => s.reply(200, addressList([address()])),
    )
    ..onGet('/v1/customer/catalog', (s) => s.reply(200, catalog()))
    ..onGet(
      '/v1/customer/bookings',
      (s) => s.reply(200, {'items': <Object?>[]}),
    )
    ..onGet('/v1/customer/service-area', (s) => s.reply(200, coverage()))
    ..onGet('/v1/customer/home/layout', (s) => s.reply(200, {'tiles': tiles}));
  await h.pumpApp(tester);
  return h;
}

void main() {
  testWidgets('the admin tiles show as a bento with badges, then All', (
    tester,
  ) async {
    final h = await _start(tester, [
      {
        'key': salonId,
        'size': 'large',
        'badge': {'kind': 'promo'},
      },
      {
        'key': electricianId,
        'size': 'large',
        'badge': {'kind': 'custom', 'text': named('Eid')},
      },
      {'key': 'e0000000-0000-4000-8000-0000000000ff', 'size': 'medium'},
      {
        'key': driverId,
        'size': 'medium',
        'title': named('Car with driver'),
        'subtitle': named('Hourly or daily'),
      },
    ]);
    expect(find.text('Car with driver'), findsOneWidget);
    expect(find.text('Hourly or daily'), findsOneWidget);
    expect(find.byType(ServiceBento), findsOneWidget);
    expect(find.byType(CategoryGrid), findsNothing);
    expect(find.text('Promo'), findsOneWidget);
    expect(find.text('Eid'), findsOneWidget);
    await tester.tap(find.text('All'));
    await h.settle(tester);
    expect(find.byType(ServicesPage), findsOneWidget);
    await h.go(tester, '/home');
    await tester.tap(find.text('Promo'));
    await h.settle(tester);
    expect(find.byType(ServicePage), findsOneWidget);
  });

  testWidgets('without tiles home keeps the category grid', (tester) async {
    await _start(tester, []);
    expect(find.byType(CategoryGrid), findsOneWidget);
  });
  testWidgets('a size the admin pinned draws without an app update', (
    tester,
  ) async {
    await _start(tester, [
      {'key': salonId, 'size': 'small'},
      {'key': electricianId, 'size': 'large'},
    ]);
    final bento = tester.widget<PaoBento>(find.byType(PaoBento));
    expect(bento.tiles.map((t) => t.size), [
      PaoBentoSize.small,
      PaoBentoSize.large,
    ]);
  });
}
