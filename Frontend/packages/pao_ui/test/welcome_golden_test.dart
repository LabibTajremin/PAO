import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

import 'golden_test.dart' show loadFonts;

const _copy = {
  'en': (
    'Welcome to PAO',
    'Your everyday helping app in Bangladesh',
    'যাহা চাও, তাহা পাও',
  ),
  'bn': (
    'PAO-তে স্বাগতম',
    'বাংলাদেশে আপনার প্রতিদিনের সাহায্যের অ্যাপ',
    'যাহা চাও, তাহা পাও',
  ),
};

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  required bool dark,
  required String lang,
}) async {
  // A 393 pt iPhone screen, the smaller of the two the phase names.
  tester.view
    ..physicalSize = const Size(393, 852)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? PaoTheme.dark() : PaoTheme.light(),
      locale: Locale(lang),
      supportedLocales: PaoLocales.all,
      localizationsDelegates: const [
        PaoL10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: page,
    ),
  );
  // The SVG pictures decode off the frame; let them land before the capture.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFonts);

  for (final dark in [false, true]) {
    for (final lang in ['en', 'bn']) {
      final name = '${dark ? 'dark' : 'light'}_$lang';
      final (title, subtitle, tagline) = _copy[lang]!;
      testWidgets('sign-in, $name', (tester) async {
        await _pump(
          tester,
          PaoSignInLayout(
            hero: const PaoArtwork('customer.signin.hero'),
            brand: 'Daily Helper',
            tagline: tagline,
            title: title,
            subtitle: subtitle,
            children: [
              PaoPhoneField(
                label: 'Mobile number',
                controller: TextEditingController(),
              ),
              const SizedBox(height: PaoSpace.lg),
              PaoButton(
                label: 'Send OTP',
                trailingIcon: Icons.send_outlined,
                onPressed: () {},
              ),
              const SizedBox(height: PaoSpace.xl),
              PaoTermsNote(onTerms: () {}, onPrivacy: () {}),
            ],
          ),
          dark: dark,
          lang: lang,
        );
        expect(find.bySemanticsLabel(title), findsOne);
        await expectLater(
          find.byType(PaoSignInLayout),
          matchesGoldenFile('goldens/signin_$name.png'),
        );
      });
      testWidgets('welcome slide, $name', (tester) async {
        await _pump(
          tester,
          Scaffold(
            body: PaoOnboardingSlide(
              illustration: const PaoArtwork('customer.onboarding.1'),
              title: title,
              body: subtitle,
            ),
          ),
          dark: dark,
          lang: lang,
        );
        await expectLater(
          find.byType(PaoOnboardingSlide),
          matchesGoldenFile('goldens/welcome_$name.png'),
        );
      });
    }
  }
}
