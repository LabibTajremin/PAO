import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/app/gate.dart';
import 'package:pao_customer/features/calls/api_customer_calls.dart';
import 'package:pao_customer/features/location/domain/places.dart';
import 'package:pao_l10n/pao_l10n.dart';

/// Long-lived services shared by every screen of the customer app. Feature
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
    required this.nidReader,
    required this.callMedia,
    this.places = const NoPlacesService(),
    AppLookService? look,
    DateTime Function()? clock,
  }) : now = clock ?? DateTime.now,
       look = look ?? AppLookService(api, MemoryLookStore(), app: 'customer'),
       gate = ProfileGate(api),
       calls = ApiCustomerCalls(api),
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

  /// Device position, for detecting the address (C06).
  final LocationService location;

  /// Dialler and share hand-off.
  final Launcher launcher;

  /// Camera and gallery.
  final PhotoSource photos;

  /// Push notifications.
  final PushService push;

  /// Reads the NID card on the device during set-up (C05).
  final NidReader nidReader;

  /// Address search on the maps provider (C06).
  final PlacesService places;

  /// Current time; injectable so countdowns are testable.
  final DateTime Function() now;

  /// Whether the signed-in customer still has to set up a profile.
  final ProfileGate gate;

  /// Free in-app calls with the provider (P34).
  final CallApi calls;

  /// Audio for one call; a fresh one per call.
  final CallMedia Function() callMedia;

  /// Tagline and illustrations the admin changes without a release (ADR-0040).
  final AppLookService look;
}
