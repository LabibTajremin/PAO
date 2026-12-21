import 'package:flutter/material.dart';
import 'package:pao_ui/src/tokens/metrics.dart';
import 'package:pao_ui/src/widgets/bento_tile.dart';

export 'package:pao_ui/src/widgets/bento_tile.dart' show PaoBentoSize;

/// One home tile: a painted illustration, a title, an optional line under it
/// and an optional badge.
class PaoBentoTile {
  /// Creates the tile.
  const PaoBentoTile({
    required this.size,
    required this.title,
    required this.art,
    this.subtitle,
    this.badge,
    this.onTap,
  });

  /// The tile's size.
  final PaoBentoSize size;

  /// The title.
  final String title;

  /// The line under the title; small tiles have no room for it.
  final String? subtitle;

  /// The illustration.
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
              height: bentoHeights[row.first.size],
              child: Row(
                children: [
                  for (final (j, t) in row.indexed) ...[
                    if (j > 0) const SizedBox(width: PaoSpace.md),
                    Expanded(child: _tile(t)),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _tile(PaoBentoTile t) => BentoCard(
    size: t.size,
    title: t.title,
    subtitle: t.subtitle,
    art: t.art,
    badge: t.badge,
    onTap: t.onTap,
    emphasis: identical(t, all),
  );
}

List<List<PaoBentoTile>> _chunks(List<PaoBentoTile> items, int size) => [
  for (var i = 0; i < items.length; i += size)
    items.sublist(i, i + size > items.length ? items.length : i + size),
];
