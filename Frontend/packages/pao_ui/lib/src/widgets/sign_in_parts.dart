import 'package:flutter/material.dart';
import 'package:pao_ui/src/tokens/colors.dart';
import 'package:pao_ui/src/tokens/metrics.dart';
import 'package:pao_ui/src/widgets/logo.dart';

/// The top of the sign-in page: the illustration, a blue wash that keeps the
/// logo readable on any image, and the logo, brand line and tagline.
class SignInHero extends StatelessWidget {
  /// Creates the hero.
  const SignInHero({
    required this.hero,
    required this.ground,
    required this.brand,
    required this.tagline,
    super.key,
  });

  /// The illustration.
  final Widget hero;

  /// The page blue the wash fades from.
  final Color ground;

  /// "Daily Helper" or "Partner".
  final String brand;

  /// The tagline.
  final String tagline;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        FittedBox(
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: 1170, child: hero),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                ground,
                ground.withValues(alpha: 0.6),
                ground.withValues(alpha: 0),
              ],
              stops: const [0, .25, .5],
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(top: PaoSpace.xxl),
            child: Column(
              children: [
                const PaoLogo(
                  variant: PaoLogoVariant.wordmark,
                  height: 52,
                  inverse: true,
                ),
                const SizedBox(height: PaoSpace.sm),
                Text(
                  brand,
                  style: text.titleLarge!.copyWith(
                    color: PaoColors.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: PaoSpace.xs),
                Text(
                  tagline,
                  textAlign: TextAlign.center,
                  style: text.titleMedium!.copyWith(color: PaoColors.onPrimary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The small bar at the top of the sign-in sheet.
class SheetHandle extends StatelessWidget {
  /// Creates the handle.
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: context.pao.hairline,
        borderRadius: const BorderRadius.all(Radius.circular(2)),
      ),
    ),
  );
}

/// The sheet heading, centred; the word "PAO" in it is drawn as the logo, as
/// the owner wants the logo instead of the written name.
class SignInTitle extends StatelessWidget {
  /// Creates the title.
  const SignInTitle(this.title, {super.key});

  /// The heading text.
  final String title;

  static const _name = 'PAO';

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineMedium!
        .copyWith(fontWeight: FontWeight.w700);
    final at = title.indexOf(_name);
    if (at < 0) {
      return Text(title, textAlign: TextAlign.center, style: style);
    }
    return Semantics(
      label: title,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            TextSpan(text: title.substring(0, at)),
            const WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: PaoLogo(variant: PaoLogoVariant.wordmark, height: 26),
            ),
            TextSpan(text: title.substring(at + _name.length)),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
