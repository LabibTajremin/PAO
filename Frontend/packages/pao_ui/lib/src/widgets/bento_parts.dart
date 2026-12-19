import 'package:flutter/material.dart';
import 'package:pao_ui/src/tokens/colors.dart';

/// A tile's title and the muted line under it.
class BentoWords extends StatelessWidget {
  /// Creates the words.
  const BentoWords({
    required this.title,
    required this.subtitle,
    required this.titleSize,
    super.key,
  });

  /// The title.
  final String title;

  /// The line under it, if any.
  final String? subtitle;

  /// The title's font size.
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    final c = context.pao;
    final subtitle = this.subtitle;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: c.ink,
          ),
        ),
        if (subtitle != null && subtitle.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.3,
              color: c.inkMuted,
            ),
          ),
        ],
      ],
    );
  }
}

/// A tile's illustration, sized to [size] and safe on dark cards.
class BentoArt extends StatelessWidget {
  /// Creates the art box.
  const BentoArt({
    required this.size,
    required this.child,
    this.plain = false,
    super.key,
  });

  /// The side of the square.
  final double size;

  /// The illustration or icon.
  final Widget child;

  /// Draws [child] as a glyph on a soft circle, for the filled "All" tile.
  final bool plain;

  @override
  Widget build(BuildContext context) {
    // A fixed square first, so painted art (an AspectRatio) and icons both
    // scale to the same box.
    final art = SizedBox.square(
      dimension: size,
      child: FittedBox(child: SizedBox.square(dimension: 64, child: child)),
    );
    if (plain) return _glyph(context, art);
    // Paintings sit on white; on a dark card the white square would show, so
    // the painting is cut to its own pale circle there.
    if (!context.pao.dark) return art;
    return ClipOval(
      child: ColoredBox(color: Colors.white, child: art),
    );
  }

  Widget _glyph(BuildContext context, Widget art) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.24),
    decoration: BoxDecoration(
      color: context.pao.onAction.withValues(alpha: 0.16),
      shape: BoxShape.circle,
    ),
    child: IconTheme.merge(
      data: IconThemeData(color: context.pao.onAction),
      child: FittedBox(child: art),
    ),
  );
}
