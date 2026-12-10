import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_ui/pao_ui.dart';

import 'support/harness.dart';

void main() {
  testWidgets('the phone field takes digits only and shows its error', (
    tester,
  ) async {
    final phone = TextEditingController();
    await pumpPao(
      tester,
      PaoPhoneField(label: 'Mobile number', controller: phone, error: 'Bad'),
    );
    await tester.enterText(find.byType(TextField), '01a7-1234567890');
    expect(phone.text, '01712345678');
    expect(find.text('+880'), findsOneWidget);
    expect(find.text('Bad'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Mobile number',
      ),
      findsOneWidget,
    );
  });

  testWidgets('terms and privacy links open their pages', (tester) async {
    final opened = <String>[];
    await pumpPao(
      tester,
      PaoTermsNote(
        onTerms: () => opened.add('terms'),
        onPrivacy: () => opened.add('privacy'),
      ),
    );
    expect(
      find.textContaining('By continuing you agree to our', findRichText: true),
      findsOneWidget,
    );
    final rich = tester.widget<RichText>(find.byType(RichText).last);
    void tapSpan(String text) {
      rich.text.visitChildren((span) {
        if (span is TextSpan && span.text == text) {
          (span.recognizer! as TapGestureRecognizer).onTap!();
          return false;
        }
        return true;
      });
    }

    tapSpan('Terms & Conditions');
    tapSpan('Privacy Policy');
    expect(opened, containsAll(['terms', 'privacy']));
  });

  testWidgets('a title without the name stays plain text', (tester) async {
    await pumpPao(
      tester,
      PaoSignInLayout(
        hero: const SizedBox(),
        brand: 'Partner',
        tagline: 'যাহা চাও, তাহা পাও',
        title: 'Welcome, partner',
        subtitle: 'Find work near you',
        children: [
          PaoButton(
            label: 'Send OTP',
            trailingIcon: Icons.send_outlined,
            onPressed: () {},
          ),
        ],
      ),
    );
    expect(find.text('Welcome, partner'), findsOneWidget);
    expect(find.text('Partner'), findsOneWidget);
    expect(find.byIcon(Icons.send_outlined), findsOneWidget);
  });
}
