import 'package:pao_api/pao_api.dart';

/// Where in the catalog an illustration belongs.
enum IllustrationLevel {
  /// A category.
  category,

  /// A service.
  service,

  /// A sub-service.
  subService,
}

/// One catalog item and the illustration the apps draw for it now (A20).
class IllustrationTarget {
  /// Creates the target.
  const IllustrationTarget({
    required this.level,
    required this.id,
    required this.parentId,
    required this.name,
    required this.iconKey,
    this.iconUrl,
  });

  /// Category, service or sub-service.
  final IllustrationLevel level;

  /// The item's ID.
  final String id;

  /// The category of a service, the service of a sub-service; empty for a
  /// category. Items sharing it sit together in the app.
  final String parentId;

  /// The item's name.
  final LocalizedText name;

  /// The library key drawn; a sub-service without its own shows its
  /// service's, as the apps do.
  final String iconKey;

  /// An uploaded illustration, drawn instead of [iconKey].
  final String? iconUrl;

  /// Whether [query] matches the name in either language or the key.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        name.en.toLowerCase().contains(q) ||
        name.bn.contains(q) ||
        iconKey.contains(q);
  }
}

/// Every category, service and sub-service, in the order the catalog lists
/// them.
List<IllustrationTarget> illustrationTargets(CatalogTree tree) => [
  for (final c in tree.categories) ...[
    IllustrationTarget(
      level: IllustrationLevel.category,
      id: c.id,
      parentId: '',
      name: c.name,
      iconKey: c.iconKey,
      iconUrl: c.iconUrl,
    ),
    for (final s in c.services) ...[
      IllustrationTarget(
        level: IllustrationLevel.service,
        id: s.id,
        parentId: c.id,
        name: s.name,
        iconKey: s.iconKey,
        iconUrl: s.iconUrl,
      ),
      for (final sub in s.subServices ?? const <SubService>[])
        IllustrationTarget(
          level: IllustrationLevel.subService,
          id: sub.id,
          parentId: s.id,
          name: sub.name,
          iconKey: sub.iconKey ?? s.iconKey,
          iconUrl: sub.iconUrl,
        ),
    ],
  ],
];
