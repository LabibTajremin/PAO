import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_partner/app/router.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/app/services.dart';
import 'package:pao_partner/features/notifications/data/api_notifications_repository.dart';
import 'package:pao_partner/features/notifications/data/push_registrar.dart';
import 'package:pao_partner/l10n/generated/partner_localizations.dart';
import 'package:pao_ui/pao_ui.dart';

/// Localisation delegates of the partner app.
const partnerDelegates = <LocalizationsDelegate<Object>>[
  PartnerL10n.delegate,
  PaoL10n.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// Root widget of PAO Partner: theme, language, offline banner and router.
class PaoApp extends StatefulWidget {
  /// Creates the app root; [initial] is the first location.
  const PaoApp({
    required this.services,
    this.initial = Routes.splash,
    this.ready,
    this.lowEnd = false,
    super.key,
  });

  /// The cold-start load the opening plays over; none skips the opening.
  final Future<void>? ready;

  /// A low-end phone: the light motion set everywhere.
  final bool lowEnd;

  /// App services.
  final AppServices services;

  /// First location.
  final String initial;

  @override
  State<PaoApp> createState() => _PaoAppState();
}

class _PaoAppState extends State<PaoApp> {
  late final GoRouter _router = partnerRouter(
    widget.services,
    initial: widget.initial,
  );

  late final PushRegistrar _push = PushRegistrar(
    sessions: widget.services.sessions,
    push: widget.services.push,
    repo: ApiNotificationsRepository(widget.services.api),
    open: (location) => unawaited(_router.push<void>(location)),
    explain: _explainPush,
  );

  Future<void> _explainPush() async {
    final context = _router.routerDelegate.navigatorKey.currentContext;
    if (context != null) await showPushReason(context);
  }

  @override
  void initState() {
    super.initState();
    _push.start();
  }

  @override
  void dispose() {
    unawaited(_push.stop());
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      widget.services.locale,
      widget.services.themeMode,
    ]),
    builder: (_, _) {
      final locale = widget.services.locale.value;
      final bangla = locale.languageCode == 'bn';
      return MaterialApp.router(
        title: 'PAO Partner',
        theme: PaoTheme.light(bangla: bangla),
        darkTheme: PaoTheme.dark(bangla: bangla),
        themeMode: widget.services.themeMode.value,
        locale: locale,
        supportedLocales: PaoLocales.all,
        localizationsDelegates: partnerDelegates,
        routerConfig: _router,
        builder: (_, child) => PaoMotionScope(
          lowEnd: widget.lowEnd,
          child: PaoOpening(
            splash: PaoSplash.partner,
            ready: widget.ready,
            child: LookScope(
              look: widget.services.look.look,
              child: OfflineBanner(
                watcher: widget.services.online,
                child: child!,
              ),
            ),
          ),
        ),
      );
    },
  );
}
