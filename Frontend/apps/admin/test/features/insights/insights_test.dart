import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/insights/presentation/insights_page.dart';
import 'package:pao_l10n/pao_l10n.dart';

import '../../support/harness.dart';

const _path = '/v1/admin/insights';

Map<String, Object?> _insights({
  List<int>? hours,
  List<Map<String, Object?>>? services,
  List<Map<String, Object?>>? areas,
  List<Map<String, Object?>>? online,
}) => {
  'today': {
    'requested': 148,
    'completed': 121,
    'missed': 9,
    'onlineNow': 312,
    'averageOnlineSeconds': 20400,
  },
  'busyHours':
      hours ??
      [
        for (var h = 0; h < 24; h++)
          if (h == 18) 40 else h,
      ],
  'services':
      services ??
      [
        {
          'serviceId': 's1',
          'name': {'en': 'Electrical', 'bn': 'ইলেকট্রিক্যাল'},
          'providers': 84,
          'today': 36,
          'missed': 2,
        },
        {
          'serviceId': 's2',
          'name': {'en': 'Plumbing', 'bn': 'প্লাম্বিং'},
          'providers': 61,
          'today': 29,
          'missed': 0,
        },
      ],
  'areas':
      areas ??
      [
        {'area': 'Mirpur', 'providers': 52, 'requests': 180, 'short': true},
        {'area': 'Uttara', 'providers': 44, 'requests': 96, 'short': false},
      ],
  'online':
      online ??
      [
        {
          'providerId': 'p1',
          'name': 'Rahim Uddin',
          'seconds': 33000,
          'jobs': 6,
        },
      ],
  'generatedAt': '2026-12-09T04:42:00Z',
};

void main() {
  testWidgets('counts, busy hours, categories, areas and online time', (
    tester,
  ) async {
    desktop(tester);
    final h = Harness.create();
    await h.signIn(tester);
    h.http.onGet(_path, (s) => s.reply(200, _insights()));
    await h.pumpApp(tester);
    await h.go(tester, Routes.insights);
    expect(find.byType(InsightsPage), findsOneWidget);
    expect(
      find.text('Today in Dhaka · updated 10:42 AM · refreshes every minute'),
      findsOneWidget,
    );
    for (final text in [
      '148',
      '121',
      '312',
      '5 h 40 m',
      'Busiest hour: 18:00',
      'Electrical',
      'Mirpur',
      'Short',
      'Rahim Uddin',
      '9 h 10 m',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.byTooltip('18:00: 40 requests'), findsOneWidget);
    expect(find.text('Missed requests'), findsNWidgets(2));
  });

  testWidgets('empty tables, a quiet day and a narrow screen', (tester) async {
    narrow(tester);
    final h = Harness.create();
    await h.signIn(tester);
    h.http.onGet(
      _path,
      (s) => s.reply(
        200,
        _insights(
          hours: List.filled(24, 0),
          services: [],
          areas: [],
          online: [],
        ),
      ),
    );
    await h.pumpApp(tester);
    await h.go(tester, Routes.insights);
    expect(find.text('No requests yet today.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No partner has been online today.'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('No services yet.'), findsOneWidget);
    expect(find.text('No requests in the last 7 days.'), findsOneWidget);
  });

  testWidgets('a failure offers a retry, refresh reloads, and Bangla reads', (
    tester,
  ) async {
    desktop(tester);
    final h = Harness.create();
    await h.signIn(tester);
    h.http.onGet(_path, (s) => s.reply(500, apiError('INTERNAL')));
    await h.pumpApp(tester);
    await h.go(tester, Routes.insights);
    expect(find.text('Try again'), findsOneWidget);
    h.http.onGet(_path, (s) => s.reply(200, _insights()));
    await tester.tap(find.text('Try again'));
    await h.settle(tester);
    expect(find.text('148'), findsOneWidget);
    await tester.tap(find.byTooltip('Refresh'));
    await h.settle(tester);
    expect(find.text('148'), findsOneWidget);
    h.services.locale.select(PaoLocales.bangla);
    await h.settle(tester);
    expect(find.text('১৪৮'), findsOneWidget);
    expect(find.text('ইলেকট্রিক্যাল'), findsOneWidget);
    expect(find.text('৫ ঘ ৪০ মি'), findsOneWidget);
  });
}
