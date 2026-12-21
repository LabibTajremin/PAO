import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:pao_core/src/device/prefs.dart';
import 'package:pao_l10n/pao_l10n.dart';

/// A [LocaleController] that starts at the language saved in [prefs], else
/// [fallback], and saves every later choice, so a reload or a link opened
/// directly keeps the language the user picked.
LocaleController savedLocale(Prefs prefs, {required Locale fallback}) {
  final saved = prefs.string(Prefs.languageKey);
  final controller = LocaleController(saved == null ? fallback : Locale(saved));
  return controller..addListener(
    () => unawaited(
      prefs.setString(Prefs.languageKey, controller.value.languageCode),
    ),
  );
}
