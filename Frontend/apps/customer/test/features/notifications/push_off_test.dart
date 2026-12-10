import 'package:flutter_test/flutter_test.dart';

import '../../support/harness.dart';

void main() {
  testWidgets('the inbox explains how to make alerts pop up when they are '
      'silent, then opens settings (C60b)', (tester) async {
    final h = await Harness.create();
    h.push.on = false;
    h.http.onGet(
      '/v1/customer/notifications',
      (s) => s.reply(200, {'items': <Object>[], 'unreadCount': 0}),
    );
    await h.signIn(tester);
    await h.pumpApp(tester, '/notifications');
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();
    expect(find.text('Turn on pop-up alerts'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(h.push.settingsOpened, 1);
  });
}
