import 'package:flutter/material.dart';
import 'package:pao_ui/pao_ui.dart';

/// One headline number on the dashboard; [onTap] opens its queue.
class KpiTile extends StatelessWidget {
  /// Creates the tile.
  const KpiTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.width = 220,
    super.key,
  });

  /// The tile's width; below 200 the icon sits above the number so the
  /// label keeps a line of its own.
  final double width;

  /// Icon beside the number.
  final IconData icon;

  /// What the number counts.
  final String label;

  /// The formatted number.
  final String value;

  /// Opens the related screen; null when the admin may not see it.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final figures = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: text.headlineSmall),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.bodySmall!.copyWith(color: context.pao.inkMuted),
        ),
      ],
    );
    final icon = PaoIconTile(icon: this.icon, size: 40);
    return SizedBox(
      width: width,
      child: PaoCard(
        onTap: onTap,
        child: width < 200
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  icon,
                  const SizedBox(height: PaoSpace.md),
                  figures,
                ],
              )
            : Row(
                children: [
                  icon,
                  const SizedBox(width: PaoSpace.md),
                  Expanded(child: figures),
                ],
              ),
      ),
    );
  }
}
