import 'package:flutter/material.dart';
import 'package:pao_admin/features/home_layout/presentation/home_tiles.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// The card size column of A15: what the tile's place gives, or a size the
/// admin pins so the tile keeps it wherever it moves.
class CardSizePicker extends StatelessWidget {
  /// Creates the picker for [item] at [place] among the shown tiles.
  const CardSizePicker({
    required this.item,
    required this.place,
    required this.onChanged,
    super.key,
  });

  /// The tile.
  final HomeLayoutItem item;

  /// Its place among the shown tiles; null when hidden.
  final int? place;

  /// Called with the pinned size, null to size it by place again.
  final ValueChanged<HomeTileSize?> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final byPlace = place == null ? null : homeTileSize(place!);
    // A hidden or eighth-and-later tile is not drawn, so a size means nothing.
    if (byPlace == null) {
      return PaoBadge(label: t.homeLayoutSizeUnderAll);
    }
    return Tooltip(
      message: t.homeLayoutSize,
      child: DropdownButton<HomeTileSize?>(
        value: item.size,
        underline: const SizedBox.shrink(),
        items: [
          DropdownMenuItem(
            child: Text(t.homeLayoutSizeAuto(sizeLabel(context, byPlace))),
          ),
          for (final size in HomeTileSize.values)
            DropdownMenuItem(
              value: size,
              child: Text(
                sizeLabel(context, PaoBentoSize.values.byName(size.value)),
              ),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

/// The admin's word for a card size.
String sizeLabel(BuildContext context, PaoBentoSize size) => switch (size) {
  PaoBentoSize.large => context.t.homeLayoutSizeLarge,
  PaoBentoSize.medium => context.t.homeLayoutSizeMedium,
  PaoBentoSize.small => context.t.homeLayoutSizeSmall,
};
