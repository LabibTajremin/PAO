import 'package:flutter/material.dart';
import 'package:pao_ui/src/tokens/colors.dart';
import 'package:pao_ui/src/widgets/service_paintings.dart';

/// Every key with a painting and the painting it shows.
final Map<String, String> paoServiceArt = {
  for (final p in paoServicePaintings) p: p,
  ...paoServiceArtAliases,
};

/// Whether [url] is a painting (a raster upload) rather than a one-colour
/// icon (SVG), which keeps its tinted leaf.
bool isPaintingUrl(String url) =>
    !Uri.parse(url).path.toLowerCase().endsWith('.svg');

/// A service's painting on a white round plate, as on the customer home.
class PaoServiceArt extends StatelessWidget {
  /// Creates the art for [iconKey]; check [has] first, unless [url] is set.
  const PaoServiceArt(this.iconKey, {this.url, this.size = 48, super.key});

  /// Whether [iconKey] has a painting.
  static bool has(String iconKey) => paoServiceArt.containsKey(iconKey);

  /// The asset path of [iconKey]'s painting.
  static String assetFor(String iconKey) =>
      'assets/services/${paoServiceArt[iconKey]}.webp';

  /// The catalog icon key.
  final String iconKey;

  /// A painting the admin uploaded, drawn instead of the shipped one.
  final String? url;

  /// Side length.
  final double size;

  Widget _shipped() => has(iconKey)
      ? Image.asset(assetFor(iconKey), package: 'pao_ui', fit: BoxFit.contain)
      : const SizedBox.shrink();

  @override
  Widget build(BuildContext context) {
    final upload = url;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        // White in both themes: the paintings are lit on white.
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: context.pao.hairline),
      ),
      // The service name beside the art is what screen readers announce.
      child: ExcludeSemantics(
        child: upload == null
            ? _shipped()
            : Image.network(
                upload,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _shipped(),
              ),
      ),
    );
  }
}
