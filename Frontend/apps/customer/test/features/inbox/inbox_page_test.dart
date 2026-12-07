import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/app/routes.dart';
import 'package:pao_customer/features/home/presentation/home_page.dart';
import 'package:pao_customer/features/inbox/domain/inbox_repository.dart';
import 'package:pao_customer/features/inbox/presentation/inbox_cubit.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';

const _inbox = '/v1/customer/inbox';

Map<String, Object?> offer({
  String id = 'o1',
  bool read = false,
  String expires = '2026-10-20T00:00:00Z',
  int? cap = 20000,
}) => {
  'id': id,
  'kind': 'offer',
  'title': 'Rahim, 20% off',
  'body': 'Book any clean this week.',
  'code': 'EID-7KQ2M9XA',
  'discountPercent': 20,
  'discountCapPaisa': ?cap,
  'expiresAt': expires,
  'read': read,
  'createdAt': '2026-10-09T03:00:00Z',
};

Map<String, Object?> message({bool read = true}) => {
  'id': 'm1',
  'kind': 'message',
  'title': 'Eid Mubarak',
  'body': 'From all of us at PAO.',
  'read': read,
  'createdAt': '2026-10-08T03:00:00Z',
};

Future<Harness> _open(
  WidgetTester tester,
  List<Map<String, Object?>> items,
) async {
  tall(tester);
  final h = await Harness.create();
  await h.signIn(tester);
  h.http.onGet(
    _inbox,
    (s) => s.reply(200, {
      'items': items,
      'unreadCount': items.where((m) => m['read'] == false).length,
    }),
  );
  await h.pumpApp(tester, Routes.inbox);
  return h;
}

bool _dot(WidgetTester tester) =>
    tester.widget<PaoBottomNav>(find.byType(PaoBottomNav)).items[2].badge;

class _Repo implements InboxRepository {
  @override
  Future<Paged<InboxMessage>> inbox({String? cursor}) async => Paged([
    InboxMessage(
      id: 'm1',
      kind: InboxKind.message,
      title: 't',
      body: 'b',
      read: false,
      createdAt: DateTime.utc(2026),
    ),
  ]);

  @override
  Future<int> unread() async => 1;

  @override
  Future<void> markRead(String id) async {}
}

void main() {
  test('marking read after closing changes nothing', () async {
    final cubit = InboxCubit(_Repo());
    await cubit.load();
    await cubit.close();
    await cubit.markRead('m1');
    expect(cubit.state.items.single.read, isFalse);
  });

  testWidgets('offers and messages filter, and the tab shows a dot', (
    tester,
  ) async {
    await _open(tester, [offer(), message()]);
    expect(find.text('Rahim, 20% off'), findsOneWidget);
    expect(find.text('Eid Mubarak'), findsOneWidget);
    expect(find.text('EID-7KQ2M9XA'), findsOneWidget);
    expect(find.text('20% off · up to ৳200'), findsOneWidget);
    expect(find.text('Valid until 20 Oct'), findsOneWidget);
    expect(_dot(tester), isTrue);
    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();
    expect(find.text('Rahim, 20% off'), findsNothing);
    await tester.tap(find.text('Offers'));
    await tester.pumpAndSettle();
    expect(find.text('Eid Mubarak'), findsNothing);
  });

  testWidgets('a tap marks an entry read once', (tester) async {
    final h = await _open(tester, [offer(), message()]);
    h.http.onPost('$_inbox/o1/read', (s) => s.reply(204, null));
    await tester.tap(find.text('Book any clean this week.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('From all of us at PAO.'));
    await tester.pumpAndSettle();
    expect(h.sent.where((o) => o.path.endsWith('/read')), hasLength(1));
    expect(find.bySemanticsLabel('Unread'), findsNothing);
  });

  testWidgets('"Use offer" copies the code and goes home', (tester) async {
    final copied = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') copied.add(call.arguments);
        return null;
      },
    );
    final h = await _open(tester, [offer(read: true, cap: null)]);
    expect(find.text('20% off'), findsOneWidget);
    h.http.onGet('/v1/customer/addresses', (s) => s.reply(500, null));
    await tester.tap(find.text('Use offer'));
    await tester.pumpAndSettle();
    expect(copied, [
      {'text': 'EID-7KQ2M9XA'},
    ]);
    expect(
      find.text('Code EID-7KQ2M9XA copied. Enter it when you book.'),
      findsOneWidget,
    );
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('an expired offer cannot be used', (tester) async {
    await _open(tester, [offer(expires: '2026-10-01T00:00:00Z')]);
    expect(find.text('Expired'), findsOneWidget);
    final button = tester.widget<PaoButton>(find.byType(PaoButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('an empty inbox says so and the tab has no dot', (tester) async {
    await _open(tester, []);
    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(_dot(tester), isFalse);
  });
}
