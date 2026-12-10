import 'package:flutter/material.dart';
import 'package:pao_ui/src/tokens/colors.dart';
import 'package:pao_ui/src/tokens/metrics.dart';
import 'package:pao_ui/src/widgets/badge.dart';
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

/// One home tile: a painted illustration on a round plate, a title and an
/// optional badge.
class PaoBentoTile {
  /// Creates the tile.
  const PaoBentoTile({
    required this.size,
    required this.title,
    required this.art,
    this.badge,
    this.onTap,
  });

  /// The tile's size.
  final PaoBentoSize size;

  /// The title.
  final String title;

  /// The illustration, drawn inside the plate.
  final Widget art;

  /// The badge text, e.g. "Promo".
  final String? badge;

  /// Opens what the tile stands for; null in a preview.
  final VoidCallback? onTap;
}

/// The symmetric home grid of C07 and M15: two large, two medium, then the
/// small tiles and "All" in one row of four.
class PaoBento extends StatelessWidget {
  /// Creates the grid of [tiles] followed by the [all] tile.
  const PaoBento({required this.tiles, required this.all, super.key});

  /// The tiles, largest first.
  final List<PaoBentoTile> tiles;

  /// The last tile, which opens everything.
  final PaoBentoTile all;

  @override
  Widget build(BuildContext context) {
    List<PaoBentoTile> sized(PaoBentoSize s) =>
        tiles.where((t) => t.size == s).toList();
    final rows = [
      ..._chunks(sized(PaoBentoSize.large), 2),
      ..._chunks(sized(PaoBentoSize.medium), 2),
      ..._chunks([...sized(PaoBentoSize.small), all], 4),
    ];
    return Column(
      children: [
        for (final (i, row) in rows.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : PaoSpace.md),
            child: SizedBox(
              height: _heights[row.first.size],
              child: Row(
                children: [
                  for (final (j, t) in row.indexed) ...[
                    if (j > 0) const SizedBox(width: PaoSpace.md),
                    Expanded(child: _Tile(tile: t)),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

const Map<PaoBentoSize, double> _heights = {
  PaoBentoSize.large: 164.0,
  PaoBentoSize.medium: 88.0,
  PaoBentoSize.small: 104.0,
};

const Map<PaoBentoSize, double> _plates = {
  PaoBentoSize.large: 76.0,
  PaoBentoSize.medium: 52.0,
  PaoBentoSize.small: 48.0,
};

List<List<PaoBentoTile>> _chunks(List<PaoBentoTile> items, int size) => [
  for (var i = 0; i < items.length; i += size)
    items.sublist(i, i + size > items.length ? items.length : i + size),
];

class _Tile extends StatelessWidget {
  const _Tile({required this.tile});

  final PaoBentoTile tile;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final plate = _Plate(size: _plates[tile.size]!, child: tile.art);
    final title = Text(
      tile.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: tile.size == PaoBentoSize.small ? TextAlign.center : null,
      style:
          (tile.size == PaoBentoSize.small ? text.labelMedium : text.titleSmall)
              ?.copyWith(fontWeight: FontWeight.w700),
    );
    final body = switch (tile.size) {
      PaoBentoSize.large => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [plate, const Spacer(), title],
      ),
      PaoBentoSize.medium => Row(
        children: [
          plate,
          const SizedBox(width: PaoSpace.sm),
          Expanded(child: title),
        ],
      ),
      PaoBentoSize.small => Column(
        children: [
          plate,
          const SizedBox(height: PaoSpace.xs),
          title,
        ],
      ),
    };
    final badge = tile.badge;
    return Semantics(
      button: tile.onTap != null,
      child: PaoCard(
        onTap: tile.onTap,
        padding: const EdgeInsets.all(PaoSpace.sm),
        child: Stack(
          children: [
            Positioned.fill(child: body),
            if (badge != null)
              PositionedDirectional(
                top: 0,
                end: 0,
                child: PaoBadge(label: badge, tone: PaoTone.accent),
              ),
          ],
        ),
      ),
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate({required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.12),
    decoration: BoxDecoration(
      color: context.pao.dark ? context.pao.elevated : Colors.white,
      shape: BoxShape.circle,
    ),
    // A fixed square first, so painted art (an AspectRatio) and icons both
    // scale to the plate.
    child: FittedBox(child: SizedBox.square(dimension: 64, child: child)),
  );
}
