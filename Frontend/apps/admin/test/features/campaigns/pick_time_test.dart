import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_form.dart';

import '../../support/harness.dart';

Future<List<DateTime?>> _pick(WidgetTester tester) async {
  desktop(tester);
  final picked = <DateTime?>[];
  await pumpPage(
    tester,
    Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async => picked.add(await pickSendTime(context)),
          child: const Text('pick'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('pick'));
  await tester.pumpAndSettle();
  return picked;
}

void main() {
  testWidgets('a date then a time make the send time', (tester) async {
    final picked = await _pick(tester);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked.single, isNotNull);
  });

  testWidgets('cancelling the date or the time picks nothing', (tester) async {
    final picked = await _pick(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(picked, [null, null]);
  });
}
