/// Route paths of the admin panel (docs/build/05-screens.md, admin table).
abstract final class Routes {
  /// A01.
  static const login = '/login';

  /// A01, replacing the temporary password.
  static const password = '/login/password';

  /// Session expired.
  static const welcomeBack = '/login/welcome-back';

  /// Role may not open a screen.
  static const denied = '/denied';

  /// A02.
  static const dashboard = '/dashboard';

  /// A18: demand, supply and online time; it shares the dashboard's screen ID.
  static const insights = '/insights';

  /// A03.
  static const catalog = '/catalog';

  /// A04.
  static const service = '/catalog/services/:id';

  /// The customer home's banners, under the catalog's screen (A03).
  static const banners = '/catalog/banners';

  /// Both apps' home tiles (A15, A15b), under the catalog's screen (A03).
  static const homeLayout = '/catalog/home-layout';

  /// Every catalog item's illustration (A20), under the catalog's screen (A03).
  static const illustrations = '/catalog/illustrations';

  /// Licence types (ADR-0050), under the catalog's screen (A03).
  static const licenceTypes = '/catalog/licence-types';

  /// Appearance › Illustrations, under the settings screen (A12).
  static const appearance = '/settings/appearance/illustrations';

  /// A05.
  static const verification = '/verification';

  /// Caterers' menu photos to review (A14), beside the verification queue.
  static const menuPhotos = '/menu-photos';

  /// A06.
  static const review = '/verification/:providerId';

  /// A07.
  static const level2 = '/level2';

  /// A08.
  static const providers = '/providers';

  /// A09.
  static const customers = '/customers';

  /// A10.
  static const bookings = '/bookings';

  /// A11.
  static const complaints = '/complaints';

  /// Scheduled-delivery orders, part of the bookings monitor (ADR-0041).
  static const orders = '/orders';

  /// A12.
  static const settings = '/settings';

  /// A16: offers and messages to customers.
  static const campaigns = '/campaigns';

  /// Merchant payments to confirm or reject (ADR-0035 §4).
  static const payments = '/billing/payments';

  /// One merchant's ledger.
  static const ledger = '/billing/merchants/:providerId';

  /// The ledger of merchant [providerId].
  static String ledgerOf(String providerId) => '/billing/merchants/$providerId';

  /// A service in the editor.
  static String serviceOf(String id) => '/catalog/services/$id';

  /// A provider's verification review.
  static String reviewOf(String providerId) => '/verification/$providerId';

  /// One record under a list route, e.g. `detail(providers, id)`.
  static String detail(String list, String id) => '$list/$id';

  /// A settings tab: `admins`, `roles` or `audit`; empty for settings.
  static String settingsTab(String tab) =>
      tab.isEmpty ? settings : '$settings/$tab';

  /// Screen ID per route, checked against the admin's screens.
  static const Map<String, String> screens = {
    dashboard: 'A02',
    insights: 'A02',
    catalog: 'A03',
    service: 'A04',
    banners: 'A03',
    homeLayout: 'A03',
    illustrations: 'A03',
    licenceTypes: 'A03',
    appearance: 'A12',
    verification: 'A05',
    review: 'A06',
    menuPhotos: 'A05',
    level2: 'A07',
    providers: 'A08',
    '/providers/:id': 'A08',
    customers: 'A09',
    '/customers/:id': 'A09',
    bookings: 'A10',
    '/bookings/:id': 'A10',
    orders: 'A10',
    '/orders/:id': 'A10',
    complaints: 'A11',
    '/complaints/:id': 'A11',
    settings: 'A12',
    '/settings/:tab': 'A12',
    campaigns: 'A16',
  };

  /// Open without signing in.
  static const Set<String> public = {login, welcomeBack};
}
