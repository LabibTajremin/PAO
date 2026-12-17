import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_ui/pao_ui.dart';

import 'support/harness.dart';

void main() {
  testWidgets('session expired offers sign-in in both languages', (
    tester,
  ) async {
    var opened = false;
    await pumpPao(tester, PaoSessionExpiredView(onSignIn: () => opened = true));
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byType(PaoLogo), findsOneWidget);
    expect(find.text('PAO'), findsNothing);
    await tester.tap(find.text('Continue'));
    expect(opened, isTrue);
    await pumpPao(
      tester,
      PaoSessionExpiredView(onSignIn: () {}),
      locale: const Locale('bn'),
    );
    expect(find.text('আবার স্বাগতম'), findsOneWidget);
  });

  testWidgets('access denied names the dead end and can lead home', (
    tester,
  ) async {
    await pumpPao(tester, PaoAccessDeniedView(key: UniqueKey()));
    expect(find.text('No access'), findsOneWidget);
    expect(find.text('You do not have access to this screen.'), findsOneWidget);
    expect(find.text('Back to home'), findsNothing);
    var home = false;
    await pumpPao(tester, PaoAccessDeniedView(onHome: () => home = true));
    await tester.tap(find.text('Back to home'));
    expect(home, isTrue);
  });

  testWidgets('not found explains the dead link and can lead home', (
    tester,
  ) async {
    await pumpPao(tester, PaoNotFoundView(key: UniqueKey()));
    expect(find.text('Not found'), findsOneWidget);
    expect(find.text('Back to home'), findsNothing);
    var home = false;
    await pumpPao(tester, PaoNotFoundView(onHome: () => home = true));
    await tester.tap(find.text('Back to home'));
    expect(home, isTrue);
    await pumpPao(tester, const PaoNotFoundView(), locale: const Locale('bn'));
    expect(find.text('পাওয়া যায়নি'), findsOneWidget);
  });
}
