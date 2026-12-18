import 'package:flutter/material.dart';
import 'package:pao_admin/features/illustrations/domain/illustration_target.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Every illustration the apps ship, each with how many catalog items draw
/// it, so an unused or overused one is easy to spot (A20).
class IllustrationLibrary extends StatelessWidget {
  /// Creates the grid.
  const IllustrationLibrary({
    required this.targets,
    required this.onOpen,
    super.key,
  });

  /// Every catalog item, to count each illustration's use.
  final List<IllustrationTarget> targets;

  /// Shows the catalog items that use an illustration.
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) => GridView.extent(
    maxCrossAxisExtent: 160,
    mainAxisSpacing: PaoSpace.md,
    crossAxisSpacing: PaoSpace.md,
    childAspectRatio: 0.8,
    children: [
      for (final key in paoServicePaintings)
        _Tile(
          iconKey: key,
          uses: targets.where((t) => t.iconKey == key).length,
          onTap: () => onOpen(key),
        ),
    ],
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.iconKey, required this.uses, required this.onTap});

  final String iconKey;
  final int uses;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PaoCard(
    onTap: onTap,
    padding: const EdgeInsets.all(PaoSpace.md),
    child: Column(
      children: [
        PaoIconTile.service(iconKey: iconKey, size: 72),
        const SizedBox(height: PaoSpace.sm),
        Text(iconKey, maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(
          context.t.illustrationsUsedBy(uses),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: uses == 0 ? context.pao.dangerInk : context.pao.inkMuted,
          ),
        ),
      ],
    ),
  );
}
