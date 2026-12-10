import 'package:flutter/material.dart';
import 'package:pao_ui/src/tokens/colors.dart';

/// The painted service illustrations every app ships (`assets/services/`),
/// grouped as the admin's icon picker shows them; each is named after what it
/// shows, so a sub-service gets its own (a ceiling fan for fan installation;
/// ADR-0052).
const paoServicePaintings = [
  // Electrical.
  'electrician',
  'ceiling-fan',
  'light-switch',
  'socket',
  'circuit-breaker',
  'wiring',
  'light-fitting',
  'cctv',
  'generator',
  'ips',
  'water-pump',
  // Plumbing.
  'plumbing',
  'tap',
  'pipe-leak',
  'basin',
  'commode',
  'drain',
  'water-tank',
  'geyser',
  'water-purifier',
  'shower',
  // Appliances.
  'ac',
  'ac-cleaning',
  'ac-gas',
  'ac-repair',
  'ac-install',
  'ac-uninstall',
  'washing-machine',
  'fridge',
  'tv-repair',
  'microwave',
  'gas-stove',
  'kitchen-hood',
  // Beauty.
  'salon',
  'haircut',
  'facial',
  'manicure',
  'pedicure',
  'mehedi',
  'threading',
  'makeup',
  'hair-dryer',
  'massage',
  // Food.
  'catering',
  'meal',
  'biryani',
  'snacks',
  'cook',
  'lunch-box',
  'veg-lunch',
  'party-platter',
  'cake',
  'tea',
  // Bazar.
  'bazar',
  'bazar-small',
  'bazar-medium',
  'bazar-large',
  'grocery-delivery',
  'shopping-list',
  // Home.
  'cleaning',
  'home-cleaning',
  'sofa-cleaning',
  'pest-control',
  'pest-spray',
  'carpenter',
  'painter',
  'locksmith',
  'gardening',
  'ironing',
  'home-worker',
  'house-shifting',
  // People.
  'driver',
  'car-key',
  'car-wash',
  'tutor',
  'nurse',
  'babysitter',
  'computer-repair',
  'mobile-repair',
  'tailor',
  'photographer',
  'decoration',
];

/// Older catalog icon keys and the painting each shows, so a category or
/// service keyed before the library grew still gets a painting (item 30).
const paoServiceArtAliases = {
  'appliance': 'ac',
  'beauty': 'salon',
  'grooming': 'salon',
  'grocery': 'bazar',
  'chef': 'catering',
  'food': 'catering',
  'homemade-food': 'lunch-box',
  'deep-clean': 'cleaning',
  'laundry': 'ironing',
  'painting': 'painter',
  'carpentry': 'carpenter',
  'water-filter': 'water-purifier',
  'spa': 'massage',
  'moving': 'house-shifting',
  'tailoring': 'tailor',
  'babysitting': 'babysitter',
  'elderly-care': 'nurse',
  'nursing': 'nurse',
  'tutoring': 'tutor',
  'photography': 'photographer',
  'security': 'locksmith',
  'courier': 'grocery-delivery',
};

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
