import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_partner/app/gate.dart';
import 'package:pao_partner/features/calls/api_partner_calls.dart';

/// Long-lived services shared by every screen of the partner app. Feature
/// repositories are built from [api].
class AppServices {
  /// Bundles the services.
  AppServices({
    required this.sessions,
    required this.permissions,
    required this.locale,
    required this.api,
    required this.prefs,
    required this.online,
    required this.location,
    required this.launcher,
    required this.photos,
    required this.push,
    required this.callMedia,
    LicenceReader? licenceReader,
    AppLookService? look,
    DateTime Function()? clock,
  }) : now = clock ?? DateTime.now,
       licenceReader = licenceReader ?? MlKitLicenceReader(),
       look = look ?? AppLookService(api, MemoryLookStore(), app: 'partner'),
       gate = ProviderGate(api, permissions),
       calls = ApiPartnerCalls(api),
       themeMode = ThemeModeController(prefs);

  /// The signed-in session.
  final SessionManager sessions;

  /// What the account may see and do.
  final PermissionService permissions;

  /// The language the app shows.
  final LocaleController locale;

  /// Authenticated client for the PAO API.
  final Dio api;

  /// Settings that survive restarts.
  final Prefs prefs;

  /// Light, dark or system appearance, saved in [prefs].
  final ThemeModeController themeMode;

  /// Whether the device has a network (C36).
  final ValueNotifier<bool> online;

  /// Device position, for going online.
  final LocationService location;

  /// Maps and dialler hand-off.
  final Launcher launcher;

  /// Camera and gallery.
  final PhotoSource photos;

  /// Push notifications.
  final PushService push;

  /// Reads a licence photo on the device (item 31).
  final LicenceReader licenceReader;

  /// Current time; injectable so countdowns are testable.
  final DateTime Function() now;

  /// The verification gate.
  final ProviderGate gate;

  /// Free in-app calls with the customer (P34).
  final CallApi calls;

  /// Audio for one call; a fresh one per call.
  final CallMedia Function() callMedia;

  /// Tagline and illustrations the admin changes without a release (ADR-0040).
  final AppLookService look;
}
