import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the language starts at the fallback, then the saved choice', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await Prefs.open();
    final first = savedLocale(prefs, fallback: PaoLocales.english);
    expect(first.value, PaoLocales.english);
    first.select(PaoLocales.bangla);
    await Future<void>.delayed(Duration.zero);
    final next = savedLocale(prefs, fallback: PaoLocales.english);
    expect(next.value, const Locale('bn'));
  });
}
