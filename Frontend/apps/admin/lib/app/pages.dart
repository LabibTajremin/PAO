import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/app/services.dart';
import 'package:pao_admin/features/appearance/presentation/artwork_page.dart';
import 'package:pao_admin/features/auth/presentation/login_page.dart';
import 'package:pao_admin/features/auth/presentation/password_page.dart';
import 'package:pao_admin/features/banners/presentation/banners_page.dart';
import 'package:pao_admin/features/billing/data/api_billing_repository.dart';
import 'package:pao_admin/features/billing/domain/billing_repository.dart';
import 'package:pao_admin/features/billing/presentation/ledger_page.dart';
import 'package:pao_admin/features/billing/presentation/payments_page.dart';
import 'package:pao_admin/features/bookings/presentation/booking_detail_page.dart';
import 'package:pao_admin/features/bookings/presentation/bookings_page.dart';
import 'package:pao_admin/features/campaigns/presentation/campaigns_page.dart';
import 'package:pao_admin/features/catalog/presentation/catalog_page.dart';
import 'package:pao_admin/features/catalog/presentation/service_editor_page.dart';
import 'package:pao_admin/features/complaints/presentation/complaint_detail_page.dart';
import 'package:pao_admin/features/complaints/presentation/complaints_page.dart';
import 'package:pao_admin/features/customers/presentation/customer_detail_page.dart';
import 'package:pao_admin/features/customers/presentation/customers_page.dart';
import 'package:pao_admin/features/dashboard/presentation/dashboard_page.dart';
import 'package:pao_admin/features/home_layout/presentation/home_layout_page.dart';
import 'package:pao_admin/features/illustrations/presentation/illustrations_page.dart';
import 'package:pao_admin/features/insights/presentation/insights_page.dart';
import 'package:pao_admin/features/level2/data/api_level2_repository.dart';
import 'package:pao_admin/features/level2/presentation/level2_page.dart';
import 'package:pao_admin/features/licences/licence_review_repository.dart';
import 'package:pao_admin/features/licences/licence_types_page.dart';
import 'package:pao_admin/features/menu_photos/menu_photo_repository.dart';
import 'package:pao_admin/features/menu_photos/menu_photos_page.dart';
import 'package:pao_admin/features/orders/order_detail_page.dart';
import 'package:pao_admin/features/orders/orders_page.dart';
import 'package:pao_admin/features/providers/presentation/provider_detail_page.dart';
import 'package:pao_admin/features/providers/presentation/providers_page.dart';
import 'package:pao_admin/features/settings/presentation/settings_page.dart';
import 'package:pao_admin/features/verification/data/api_verification_repository.dart';
import 'package:pao_admin/features/verification/presentation/queue_page.dart';
import 'package:pao_admin/features/verification/presentation/review_page.dart';
import 'package:pao_admin/shared/dead_ends.dart';
import 'package:pao_ui/pao_ui.dart';

/// The record route [path] (`.../:id`) builds [build] for a well-formed ID.
GoRoute _detail(String path, Widget Function(String id) build) =>
    _page(path, (state) => byId(state.pathParameters['id']!, build));

GoRoute _page(String path, Widget Function(GoRouterState state) build) =>
    GoRoute(path: path, builder: (_, state) => build(state));

/// Login, password change and the full-screen states.
List<RouteBase> entryRoutes(AppServices s) => [
  _page(Routes.login, (_) => LoginPage(services: s)),
  _page(Routes.password, (_) => PasswordPage(services: s)),
  GoRoute(
    path: Routes.welcomeBack,
    builder: (context, _) => Scaffold(
      body: PaoSessionExpiredView(onSignIn: () => context.go(Routes.login)),
    ),
  ),
  _page(Routes.denied, (_) => const Scaffold(body: DeniedView())),
];

/// Screens shown inside the console shell.
List<RouteBase> consoleRoutes(AppServices s) => [
  _page(Routes.dashboard, (_) => DashboardPage(services: s)),
  _page(Routes.insights, (_) => InsightsPage(services: s)),
  _page(Routes.catalog, (_) => CatalogPage(services: s)),
  _page(Routes.banners, (_) => BannersPage(services: s)),
  _page(Routes.homeLayout, (_) => HomeLayoutPage(services: s)),
  _page(Routes.illustrations, (_) => IllustrationsPage(services: s)),
  _page(Routes.licenceTypes, (_) => LicenceTypesPage(services: s)),
  _page(Routes.campaigns, (_) => CampaignsPage(services: s)),
  _page(Routes.appearance, (_) => ArtworkPage(services: s)),
  _page(
    Routes.service,
    (state) => ServiceEditorPage(
      services: s,
      id: state.pathParameters['id']!,
      categoryId: state.uri.queryParameters['category'],
    ),
  ),
  _page(
    Routes.verification,
    (_) => QueuePage(repo: ApiVerificationRepository(s.api)),
  ),
  _page(
    Routes.menuPhotos,
    (_) => MenuPhotosPage(
      repo: ApiMenuPhotoRepository(s.api),
      permissions: s.permissions,
    ),
  ),
  _page(
    Routes.review,
    (state) => byId(
      state.pathParameters['providerId']!,
      (id) => ReviewPage(
        key: ValueKey(id),
        repo: ApiVerificationRepository(s.api),
        licences: ApiLicenceReviewRepository(s.api),
        providerId: id,
        permissions: s.permissions,
      ),
    ),
  ),
  _page(
    Routes.level2,
    (_) => Level2Page(
      repo: ApiLevel2Repository(s.api, s.permissions),
      permissions: s.permissions,
      now: s.now,
    ),
  ),
  ...peopleRoutes(s),
  ...billingRoutes(s),
  _page(Routes.settings, (_) => SettingsPage(services: s)),
  _page(
    '/settings/:tab',
    (state) => SettingsPage(services: s, tab: state.pathParameters['tab']!),
  ),
];

/// Providers, customers, bookings and complaints, each a list and a detail.
List<RouteBase> peopleRoutes(AppServices s) => [
  _page(Routes.providers, (_) => ProvidersPage(services: s)),
  _detail('/providers/:id', (id) => ProviderDetailPage(services: s, id: id)),
  _page(Routes.customers, (_) => CustomersPage(services: s)),
  _detail('/customers/:id', (id) => CustomerDetailPage(services: s, id: id)),
  _page(Routes.bookings, (_) => BookingsPage(services: s)),
  _detail('/bookings/:id', (id) => BookingDetailPage(services: s, id: id)),
  _page(Routes.orders, (_) => OrdersPage(services: s)),
  _detail('/orders/:id', (id) => OrderDetailPage(services: s, id: id)),
  _page(Routes.complaints, (_) => ComplaintsPage(services: s)),
  _detail('/complaints/:id', (id) => ComplaintDetailPage(services: s, id: id)),
];

/// The payments queue and merchant ledgers, for admins with
/// `billing:manage`; the routes have no screen ID, so the permission gates
/// them here.
List<RouteBase> billingRoutes(AppServices s) {
  Widget gated(Widget page) =>
      s.permissions.can(billingPermission) ? page : const DeniedView();
  return [
    _page(
      Routes.payments,
      (_) => gated(PaymentsPage(repo: ApiBillingRepository(s.api))),
    ),
    _page(
      Routes.ledger,
      (st) => gated(
        byId(
          st.pathParameters['providerId']!,
          (id) => LedgerPage(repo: ApiBillingRepository(s.api), providerId: id),
        ),
      ),
    ),
  ];
}
