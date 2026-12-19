import 'package:flutter/material.dart';
import 'package:pao_ui/src/tokens/colors.dart';
import 'package:pao_ui/src/tokens/metrics.dart';
import 'package:pao_ui/src/widgets/badge.dart';
import 'package:pao_ui/src/widgets/bento_parts.dart';
import 'package:pao_ui/src/widgets/card.dart';

/// How big a home tile is; its place on home decides it (ADR-0046).
enum PaoBentoSize {
  /// Places 1–2: two to a row, tall.
  large,

  /// Places 3–4: two to a row, art beside the title.
  medium,

  /// Places 5–7: four to a row with "All".
  small,
}

/// Row height for each tile size, as drawn in C07 and M15.
const Map<PaoBentoSize, double> bentoHeights = {
  PaoBentoSize.large: 184.0,
  PaoBentoSize.medium: 96.0,
  PaoBentoSize.small: 112.0,
};

const Map<PaoBentoSize, double> _art = {
  PaoBentoSize.large: 118.0,
  PaoBentoSize.medium: 76.0,
  PaoBentoSize.small: 68.0,
};

/// One drawn bento tile; [emphasis] paints the "All" tile in the action colour.
class BentoCard extends StatelessWidget {
  /// Creates the tile.
  const BentoCard({
    required this.size,
    required this.title,
    required this.art,
    this.subtitle,
    this.badge,
    this.onTap,
    this.emphasis = false,
    super.key,
  });

  /// The tile's size.
  final PaoBentoSize size;

  /// The title.
  final String title;

  /// The line under the title.
  final String? subtitle;

  /// The illustration.
  final Widget art;

  /// The badge text.
  final String? badge;

  /// Opens what the tile stands for.
  final VoidCallback? onTap;

  /// Whether this is the filled "All" tile.
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final c = context.pao;
    final badge = this.badge;
    final ink = emphasis ? c.onAction : c.ink;
    final body = switch (size) {
      PaoBentoSize.large => _large(context),
      PaoBentoSize.medium => _medium(context),
      PaoBentoSize.small => _small(context, ink),
    };
    return Semantics(
      button: onTap != null,
      child: PaoCard(
        onTap: onTap,
        color: emphasis ? c.action : null,
        padding: EdgeInsets.zero,
        child: Stack(
          children: [
            Positioned.fill(child: body),
            if (badge != null)
              PositionedDirectional(
                top: PaoSpace.md,
                start: PaoSpace.md,
                child: PaoBadge(label: badge, tone: PaoTone.accent),
              ),
          ],
        ),
      ),
    );
  }

  Widget _large(BuildContext context) => Stack(
    children: [
      PositionedDirectional(
        top: PaoSpace.xs,
        end: PaoSpace.xs + 2,
        child: BentoArt(size: _art[size]!, child: art),
      ),
      PositionedDirectional(
        start: 14,
        end: PaoSpace.md,
        bottom: PaoSpace.md,
        child: BentoWords(title: title, subtitle: subtitle, titleSize: 17),
      ),
    ],
  );

  Widget _medium(BuildContext context) => Row(
    children: [
      const SizedBox(width: 2),
      BentoArt(size: _art[size]!, child: art),
      const SizedBox(width: 2),
      Expanded(
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: PaoSpace.sm),
          child: BentoWords(title: title, subtitle: subtitle, titleSize: 15),
        ),
      ),
    ],
  );

  Widget _small(BuildContext context, Color ink) => Column(
    children: [
      const SizedBox(height: PaoSpace.xs + 2),
      BentoArt(size: _art[size]!, plain: emphasis, child: art),
      const Spacer(),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: PaoSpace.xs),
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
      ),
      const SizedBox(height: PaoSpace.md),
    ],
  );
}
