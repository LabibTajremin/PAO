import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_partner/features/earnings/presentation/earnings_page.dart';
import 'package:pao_partner/features/home/presentation/active_job_banner.dart';
import 'package:pao_partner/features/profile/presentation/profile_page.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import '../job/job_fixtures.dart';

Future<Harness> _home(WidgetTester tester, List<Object?> tiles) async {
  tallScreen(tester);
  final h = await Harness.create();
  await h.signIn(tester);
  h.http
    ..onGet(
      '/v1/provider/earnings/summary',
      (s) => s.reply(200, {
        'period': 'day',
        'from': '2026-10-09',
        'to': '2026-10-09',
        'total': 0,
        'jobs': 0,
        'buckets': <Object?>[],
      }),
    )
    ..onGet(
      '/v1/provider/jobs',
      (s) => s.reply(
        200,
        (RequestOptions o) => {
          'items': o.queryParameters['tab'] == 'requests'
              ? <Object?>[]
              : [summary(id: 'j2', status: 'in_progress')],
        },
      ),
    )
    ..onGet('/v1/provider/home/layout', (s) => s.reply(200, {'tiles': tiles}));
  await h.pumpApp(tester);
  return h;
}

void main() {
  testWidgets('the admin tiles show with badges; tiles and All open screens', (
    tester,
  ) async {
    final h = await _home(tester, [
      {
        'key': 'earnings',
        'size': 'large',
        'badge': {'kind': 'new'},
      },
      {
        'key': 'help',
        'size': 'large',
        'badge': {
          'kind': 'custom',
          'text': {'en': 'Ask us', 'bn': 'জিজ্ঞেস'},
        },
      },
      {'key': 'wallet', 'size': 'medium'},
      {
        'key': 'schedule',
        'size': 'medium',
        'title': {'en': 'My hours', 'bn': 'আমার সময়'},
        'subtitle': {'en': 'Pick your days', 'bn': 'দিন বাছুন'},
      },
    ]);
    expect(find.text('My hours'), findsOneWidget);
    expect(find.text('Pick your days'), findsOneWidget);
    expect(find.byType(ActiveJobBanner), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(find.text('Ask us'), findsOneWidget);
    expect(find.text('Job requests'), findsNothing);
    await tester.tap(find.text('NEW'));
    await h.settle(tester);
    expect(find.byType(EarningsPage), findsOneWidget);
    await tester.pageBack();
    await h.settle(tester);
    await tester.tap(find.text('All'));
    await h.settle(tester);
    expect(find.byType(ProfilePage), findsOneWidget);
    await h.go(tester, '/home');
    await tester.tap(find.byType(ActiveJobBanner));
    await h.settle(tester);
    expect(find.byType(ActiveJobBanner), findsNothing);
  });
  testWidgets('a size the admin pinned draws without an app update', (
    tester,
  ) async {
    await _home(tester, [
      {'key': 'earnings', 'size': 'small'},
      {'key': 'jobs', 'size': 'large'},
    ]);
    final bento = tester.widget<PaoBento>(find.byType(PaoBento));
    expect(bento.tiles.map((t) => t.size), [
      PaoBentoSize.small,
      PaoBentoSize.large,
    ]);
  });
}
