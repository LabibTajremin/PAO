import 'package:flutter/material.dart';
import 'package:pao_ui/src/tokens/colors.dart';

/// The painted service illustrations every app ships (`assets/services/`),
/// keyed by catalog icon key. Related keys share a painting so a category and
/// its services look alike (item 30: every service view shows its painting).
const paoServiceArt = {
  'electrician': 'electrician',
  'ac': 'ac',
  'appliance': 'ac',
  'plumbing': 'plumbing',
  'salon': 'salon',
  'beauty': 'salon',
  'grooming': 'salon',
  'driver': 'driver',
  'bazar': 'bazar',
  'grocery': 'bazar',
  'catering': 'catering',
  'chef': 'catering',
  'food': 'catering',
  'homemade-food': 'catering',
  'cleaning': 'cleaning',
  'deep-clean': 'cleaning',
  'pest-control': 'pest-control',
  'laundry': 'home-worker',
  'home-worker': 'home-worker',
};

/// A service's painting on a white round plate, as on the customer home.
class PaoServiceArt extends StatelessWidget {
  /// Creates the art for [iconKey]; check [has] first.
  const PaoServiceArt(this.iconKey, {this.size = 48, super.key});

  /// Whether [iconKey] has a painting.
  static bool has(String iconKey) => paoServiceArt.containsKey(iconKey);

  /// The asset path of [iconKey]'s painting.
  static String assetFor(String iconKey) =>
      'assets/services/${paoServiceArt[iconKey]}.webp';

  /// The catalog icon key.
  final String iconKey;

  /// Side length.
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * 0.08),
    decoration: BoxDecoration(
      // White in both themes: the paintings are lit on white.
      color: Colors.white,
      shape: BoxShape.circle,
      border: Border.all(color: context.pao.hairline),
    ),
    // The service name beside the art is what screen readers announce.
    child: ExcludeSemantics(
      child: Image.asset(
        assetFor(iconKey),
        package: 'pao_ui',
        fit: BoxFit.contain,
      ),
    ),
  );
}
