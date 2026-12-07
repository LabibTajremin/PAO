import 'package:pao_api/pao_api.dart';

/// The home tiles of both apps as admins arrange them (A15, A15b; ADR-0046).
abstract interface class HomeLayoutRepository {
  /// Every tile of [app] in order, hidden ones too.
  Future<List<HomeLayoutItem>> load(HomeApp app);

  /// Replaces the order, switches and badges of [app]; returns what was kept.
  Future<List<HomeLayoutItem>> save(HomeApp app, List<HomeLayoutItem> items);

  /// Every service, to name and draw the customer tiles.
  Future<List<Service>> services();
}
