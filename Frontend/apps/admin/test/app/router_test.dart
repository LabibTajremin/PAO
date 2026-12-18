import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/app/router.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/auth/presentation/login_page.dart';
import 'package:pao_admin/features/catalog/presentation/catalog_page.dart';
import 'package:pao_admin/features/catalog/presentation/service_editor_page.dart';
import 'package:pao_admin/features/dashboard/presentation/dashboard_page.dart';
import 'package:pao_admin/features/insights/presentation/insights_page.dart';
import 'package:pao_admin/features/settings/presentation/settings_page.dart';
import 'package:pao_ui/pao_ui.dart';

import '../features/providers/fixtures.dart';
import '../support/harness.dart';

/// The page that renders screen [id]; screens still being built show their ID.
Finder _screen(String id) => switch (id) {
  'A02' => find.byType(DashboardPage),
  'A03' => find.byType(CatalogPage),
  'A04' => find.byType(ServiceEditorPage),
  'A12' => find.byType(SettingsPage),
  'A18' => find.byType(InsightsPage),
  _ => find.text(id),
};

void main() {
  testWidgets('signed-out admins land on login', (tester) async {
    desktop(tester);
    final h = Harness.create();
    await h.pumpApp(tester);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('a super admin reaches every console screen from the menu', (
    tester,
  ) async {
    desktop(tester);
    final h = Harness.create();
    await h.signIn(tester);
    await h.pumpApp(tester);
    expect(_screen('A02'), findsOneWidget);
    for (final (menu, screen) in [
      ('Insights', 'A18'),
      ('Verification', 'Verification queue'),
      ('Level 2 sessions', 'Schedule session'),
      ('Catalog', 'A03'),
      ('Providers', 'Search providers by name or phone'),
      ('Customers', 'Search customers by name or phone'),
      ('Activities', 'Refreshes every 30 seconds'),
      (
        'Photo review',
        "Customers see a caterer's photo only after it is approved",
      ),
      ('Complaints', 'Assigned to me'),
      ('Settings', 'A12'),
      ('Inbox & offers', 'Offers and messages'),
    ]) {
      // The menu scrolls; with CI's fonts the last entries sit below the fold.
      await tester.ensureVisible(find.text(menu));
      await tester.tap(find.text(menu));
      await h.settle(tester);
      expect(_screen(screen), findsOneWidget, reason: menu);
    }
    for (final (path, screen) in [
      (Routes.serviceOf('s1'), 'A04'),
      (
        Routes.reviewOf('10000000-0000-4000-8000-000000000001'),
        'Verification review',
      ),
      (Routes.detail(Routes.providers, providerId), 'All providers'),
      (Routes.detail(Routes.customers, customerId), 'All customers'),
      (Routes.detail(Routes.bookings, bookingId), 'All bookings'),
      (Routes.detail(Routes.complaints, providerId), 'All complaints'),
      (Routes.settingsTab('audit'), 'A12'),
      (Routes.settingsTab(''), 'A12'),
    ]) {
      await h.go(tester, path);
      expect(_screen(screen), findsOneWidget, reason: path);
    }
  });

  testWidgets('a link with a malformed ID is not found and leads home', (
    tester,
  ) async {
    desktop(tester);
    final h = Harness.create();
    await h.signIn(tester);
    await h.pumpApp(tester);
    for (final list in [Routes.providers, Routes.bookings, Routes.orders]) {
      await h.go(tester, Routes.detail(list, 'not-an-id'));
      expect(find.text('Not found'), findsOneWidget, reason: list);
    }
    await h.go(tester, Routes.reviewOf('n'));
    await tester.tap(find.text('Back to home'));
    await h.settle(tester);
    expect(find.byType(DashboardPage), findsOneWidget);
  });

  testWidgets('the menu shows only permitted screens; others are denied', (
    tester,
  ) async {
    narrow(tester);
    final h = Harness.create();
    await h.signIn(tester, screens: ['A02', 'A05']);
    await h.pumpApp(tester);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('Verification'), findsOneWidget);
    expect(find.text('Catalog'), findsNothing);
    await h.go(tester, Routes.catalog);
    expect(find.byType(PaoAccessDeniedView), findsOneWidget);
  });

  testWidgets('an expired session asks to sign in again', (tester) async {
    desktop(tester);
    final h = Harness.create();
    await h.signIn(tester);
    await h.pumpApp(tester);
    await h.services.sessions.signOut(expired: true);
    await h.settle(tester);
    expect(find.byType(PaoSessionExpiredView), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await h.settle(tester);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('log out ends the session even if the call fails', (
    tester,
  ) async {
    desktop(tester);
    final h = Harness.create();
    await h.signIn(tester);
    await h.pumpApp(tester);
    h.http.onPost('/v1/auth/logout', (s) => s.reply(500, null));
    await tester.tap(find.text('Log out'));
    await h.settle(tester);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(h.sent.last.path, '/v1/auth/logout');
  });

  test('the password gate holds until the password is replaced', () {
    expect(
      passwordGate(mustChange: true, path: Routes.dashboard),
      Routes.password,
    );
    expect(passwordGate(mustChange: true, path: Routes.password), isNull);
    expect(
      passwordGate(mustChange: false, path: Routes.password),
      Routes.dashboard,
    );
    expect(passwordGate(mustChange: false, path: Routes.catalog), isNull);
  });
}
