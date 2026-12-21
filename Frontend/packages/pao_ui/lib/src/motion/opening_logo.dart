import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pao_ui/src/tokens/motion.dart';

/// One app's native splash (`tools/brand/splash.sh`), in its app icon's
/// colours and the same in light and dark mode, so the hand-over to Flutter
/// shows no flash.
enum PaoSplash {
  /// The customer app: the cream wordmark on royal blue.
  customer(
    background: Color(0xFF1E3FAE),
    ink: Color(0xFFFBF9F5),
    layers: 'opening',
  ),

  /// The partner app: the blue wordmark with "Partner" under it on cream,
  /// the reverse of the customer app like its icon.
  partner(
    background: Color(0xFFF4F1EA),
    ink: Color(0xFF1E3FAE),
    layers: 'opening/partner',
  );

  PaoSplash({
    required this.background,
    required this.ink,
    required this.layers,
  });

  /// The background, the same in both modes.
  final Color background;

  /// The wordmark's colour, also used for the slow-load progress line.
  final Color ink;

  /// The folder of the tile and letter layers under `assets/brand/`.
  final String layers;

  /// The tile's size on every platform, in logical pixels; the tile vanishes
  /// into [background] and leaves the wordmark.
  static const tile = 240.0;
}

/// The splash tile drawn as four layers, so each letter of PAO can settle on
/// its own, 60 ms apart: it dips to 92% and settles back on
/// [PaoMotion.gentleBack]. Every letter starts and ends at full size, so the
/// first frame is the native splash exactly and nothing jumps at the hand-over.
class OpeningLogo extends StatelessWidget {
  /// Draws [splash]'s logo with its letters at [progress] of their settle.
  const OpeningLogo({
    required this.progress,
    this.splash = PaoSplash.customer,
    super.key,
  });

  /// The settle, 0 to 1.
  final Animation<double> progress;

  /// Whose splash it draws.
  final PaoSplash splash;

  static const _letters = ['P', 'A', 'O'];

  static final _dip = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: 0.92,
      ).chain(CurveTween(curve: PaoMotion.exit)),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0.92,
        end: 1,
      ).chain(CurveTween(curve: PaoMotion.gentleBack)),
      weight: 70,
    ),
  ]);

  static String _asset(PaoSplash splash, String layer) =>
      'assets/brand/${splash.layers}/$layer.svg';

  Widget _layer(String layer) => SvgPicture.asset(
    _asset(splash, layer),
    package: 'pao_ui',
    width: PaoSplash.tile,
    height: PaoSplash.tile,
  );

  Animation<double> _letter(int i) {
    final total = PaoMotion.letterStagger * 2 + PaoMotion.base;
    final start = PaoMotion.letterStagger * i;
    return CurvedAnimation(
      parent: progress,
      curve: Interval(
        start.inMicroseconds / total.inMicroseconds,
        (start + PaoMotion.base).inMicroseconds / total.inMicroseconds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'PAO',
    image: true,
    child: SizedBox.square(
      dimension: PaoSplash.tile,
      child: Stack(
        children: [
          _layer('tile'),
          for (final (i, l) in _letters.indexed)
            ScaleTransition(scale: _dip.animate(_letter(i)), child: _layer(l)),
        ],
      ),
    ),
  );
}

/// How long the letters take to settle.
Duration get openingSettle => PaoMotion.letterStagger * 2 + PaoMotion.base;

/// Loads [splash]'s opening layers into the SVG cache, so the first Flutter
/// frame can draw the splash logo; `main` awaits it before `runApp`.
Future<void> precacheOpening([PaoSplash splash = PaoSplash.customer]) =>
    Future.wait([
      for (final layer in ['tile', 'P', 'A', 'O'])
        _cache(OpeningLogo._asset(splash, layer)),
    ]);

Future<void> _cache(String asset) {
  final loader = SvgAssetLoader(asset, packageName: 'pao_ui');
  return svg.cache.putIfAbsent(
    loader.cacheKey(null),
    () => loader.loadBytes(null),
  );
}
