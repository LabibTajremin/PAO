import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_ui/pao_ui.dart';

/// "No access", with the way back to the dashboard (WROL-0159).
class DeniedView extends StatelessWidget {
  /// Creates the view.
  const DeniedView({super.key});

  @override
  Widget build(BuildContext context) =>
      PaoAccessDeniedView(onHome: () => context.go(Routes.dashboard));
}

/// "Not found", with the way back to the dashboard.
class NotFoundView extends StatelessWidget {
  /// Creates the view.
  const NotFoundView({super.key});

  @override
  Widget build(BuildContext context) =>
      PaoNotFoundView(onHome: () => context.go(Routes.dashboard));
}

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// Every record ID is a UUID, so a link with anything else is a dead link:
/// it shows [NotFoundView] at once instead of asking the API.
Widget byId(String id, Widget Function(String id) build) =>
    _uuid.hasMatch(id) ? build(id) : const NotFoundView();
