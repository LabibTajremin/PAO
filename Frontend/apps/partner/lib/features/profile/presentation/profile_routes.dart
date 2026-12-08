import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/app/services.dart';
import 'package:pao_partner/features/catering/presentation/menu_photos_page.dart';
import 'package:pao_partner/features/catering/presentation/setup_page.dart';
import 'package:pao_partner/features/licences/presentation/licence_form_page.dart';
import 'package:pao_partner/features/profile/presentation/appearance_page.dart';
import 'package:pao_partner/features/profile/presentation/documents_page.dart';
import 'package:pao_partner/features/profile/presentation/help_page.dart';
import 'package:pao_partner/features/profile/presentation/language_page.dart';
import 'package:pao_partner/features/profile/presentation/level_page.dart';
import 'package:pao_partner/features/profile/presentation/profile_page.dart';
import 'package:pao_partner/features/profile/presentation/public_profile_page.dart';
import 'package:pao_partner/features/profile/presentation/reviews_page.dart';
import 'package:pao_partner/features/profile/presentation/services_page.dart';

/// The profile tab (M28) and its sub-pages (M29–M35, M38, M39), shown over
/// the tabs.
GoRoute profileRoute(AppServices s, GlobalKey<NavigatorState> root) {
  GoRoute sub(String path, Widget page) =>
      GoRoute(path: path, parentNavigatorKey: root, builder: (_, _) => page);
  return GoRoute(
    path: Routes.profile,
    builder: (_, _) => ProfilePage(services: s),
    routes: [
      sub('public', PublicProfilePage(services: s)),
      sub('reviews', ReviewsPage(services: s)),
      GoRoute(
        path: 'documents',
        parentNavigatorKey: root,
        builder: (_, _) => DocumentsPage(services: s),
        routes: [
          GoRoute(
            path: ':serviceId',
            parentNavigatorKey: root,
            builder: (_, st) => LicenceFormPage(
              services: s,
              serviceId: st.pathParameters['serviceId']!,
            ),
          ),
        ],
      ),
      GoRoute(
        path: 'catering',
        parentNavigatorKey: root,
        builder: (_, _) => SetupPage(services: s),
        routes: [sub('photos', MenuPhotosPage(services: s))],
      ),
      sub('level', LevelPage(services: s)),
      sub('services', ServicesPage(services: s)),
      sub('language', LanguagePage(services: s)),
      sub('appearance', AppearancePage(services: s)),
      sub('help', HelpPage(services: s)),
    ],
  );
}
