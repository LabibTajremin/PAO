import 'package:flutter/material.dart';
import 'package:pao_ui/src/motion/hero.dart';
import 'package:pao_ui/src/tokens/accent.dart';
import 'package:pao_ui/src/tokens/colors.dart';
import 'package:pao_ui/src/tokens/metrics.dart';
import 'package:pao_ui/src/tokens/shape.dart';
import 'package:pao_ui/src/widgets/sign_in_parts.dart';

/// The sign-in page (C03, M03): the hero illustration fills the top ~55% on
/// royal blue, with the cream logo, the [brand] line and the [tagline]
/// centred over it, and a rounded sheet with a handle, the centred [title],
/// [subtitle] and the form [children] rises over its lower edge. The page
/// scrolls, so the form stays reachable above the keyboard.
class PaoSignInLayout extends StatelessWidget {
  /// Creates the layout.
  const PaoSignInLayout({
    required this.hero,
    required this.brand,
    required this.tagline,
    required this.title,
    required this.subtitle,
    required this.children,
    super.key,
  });

  /// The illustration, usually the app's `*.signin.hero` slot.
  final Widget hero;

  /// The line under the logo: "Daily Helper" or "Partner".
  final String brand;

  /// The admin-set tagline in the current language.
  final String tagline;

  /// The sheet's heading; a "PAO" in it is drawn as the logo.
  final String title;

  /// One line under the heading.
  final String subtitle;

  /// The form.
  final List<Widget> children;

  /// The hero's share of the screen height.
  static const heroShare = .55;

  /// The blue behind the hero, the splash blue in both themes.
  static final Color ground = AccentPreset.royal.primary;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ground,
    body: LayoutBuilder(
      builder: (context, box) {
        final heroHeight = box.maxHeight * heroShare;
        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: heroHeight,
                width: box.maxWidth,
                child: SignInHero(
                  hero: PaoHero(tag: PaoHero.signInArt, child: hero),
                  ground: ground,
                  brand: brand,
                  tagline: tagline,
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: box.maxHeight - heroHeight + PaoSpace.xxl,
                ),
                child: Transform.translate(
                  offset: const Offset(0, -PaoSpace.xxl),
                  child: _sheet(context),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  Widget _sheet(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.pao.paper,
      borderRadius: PaoShape.sheet,
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        PaoSpace.xl,
        PaoSpace.md,
        PaoSpace.xl,
        PaoSpace.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetHandle(),
          const SizedBox(height: PaoSpace.xl),
          SignInTitle(title),
          const SizedBox(height: PaoSpace.sm),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge!
                .copyWith(color: context.pao.inkMuted),
          ),
          const SizedBox(height: PaoSpace.xl),
          ...children,
        ],
      ),
    ),
  );
}
