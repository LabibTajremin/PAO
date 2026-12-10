import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/src/tokens/colors.dart';

/// "By continuing you agree to our Terms & Conditions and Privacy Policy"
/// under the sign-in button (C03, M03). A link is tappable only when its
/// callback is given.
class PaoTermsNote extends StatefulWidget {
  /// Creates the note.
  const PaoTermsNote({this.onTerms, this.onPrivacy, super.key});

  /// Opens the terms.
  final VoidCallback? onTerms;

  /// Opens the privacy policy.
  final VoidCallback? onPrivacy;

  @override
  State<PaoTermsNote> createState() => _PaoTermsNoteState();
}

class _PaoTermsNoteState extends State<PaoTermsNote> {
  final _terms = TapGestureRecognizer();
  final _privacy = TapGestureRecognizer();

  // The sentence is one translation with two holes, so word order stays right
  // in Bangla; these markers find the holes.
  static const _termsMark = '\u0001';
  static const _privacyMark = '\u0002';

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = PaoL10n.of(context);
    final c = context.pao;
    final style = Theme.of(context).textTheme.bodySmall!
        .copyWith(color: c.inkMuted);
    final link = style.copyWith(color: c.action, fontWeight: FontWeight.w600);
    _terms.onTap = widget.onTerms;
    _privacy.onTap = widget.onPrivacy;
    final spans = <InlineSpan>[];
    final sentence = l10n.termsAgree(_termsMark, _privacyMark);
    for (final part in sentence.split(
      RegExp('(?=[$_termsMark$_privacyMark])|(?<=[$_termsMark$_privacyMark])'),
    )) {
      spans.add(switch (part) {
        _termsMark => TextSpan(
          text: l10n.termsLink,
          style: link,
          recognizer: _terms,
        ),
        _privacyMark => TextSpan(
          text: l10n.privacyLink,
          style: link,
          recognizer: _privacy,
        ),
        _ => TextSpan(text: part),
      });
    }
    return Text.rich(
      TextSpan(style: style, children: spans),
      textAlign: TextAlign.center,
    );
  }
}
