import 'package:flutter/material.dart';
import 'package:pao_admin/features/home_layout/presentation/home_layout_cubit.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// Tiles an app's home has room for; the app adds "All" after them.
const homeTileRoom = 7;

/// The size of the tile at [place] (0-based) among the shown tiles, or null
/// when it does not fit (ADR-0046).
PaoBentoSize? homeTileSize(int place) => switch (place) {
  < 2 => PaoBentoSize.large,
  < 4 => PaoBentoSize.medium,
  < homeTileRoom => PaoBentoSize.small,
  _ => null,
};

/// The size [item] is drawn at from [place], as the app will: the admin's
/// pinned size, else the one its place gives; null when it is hidden or falls
/// under "All".
PaoBentoSize? shownSize(HomeLayoutItem item, int? place) {
  if (place == null || homeTileSize(place) == null) return null;
  final pinned = item.size;
  return pinned == null
      ? homeTileSize(place)
      : PaoBentoSize.values.byName(pinned.value);
}

/// Where each tile lands on home: its place among the shown tiles, or null
/// for a hidden tile.
List<int?> homePlaces(List<HomeLayoutItem> items) {
  var place = 0;
  return [
    for (final i in items)
      if (i.visible) place++ else null,
  ];
}

/// Names and draws the tiles of the app being edited.
extension HomeTileLook on HomeLayoutState {
  /// The tile's name as the app shows it: the admin's own, else the app's.
  String title(BuildContext context, HomeLayoutItem item) {
    final key = item.key;
    if (item.title case final own?) return context.local(own);
    if (app == HomeApp.customer) {
      final service = services[key];
      return service == null ? key : context.local(service.name);
    }
    final t = context.t;
    return switch (key) {
      'earnings' => t.homeLayoutTileEarnings,
      'jobs' => t.homeLayoutTileJobs,
      'documents' => t.homeLayoutTileDocuments,
      'schedule' => t.homeLayoutTileSchedule,
      'ratings' => t.homeLayoutTileRatings,
      'training' => t.homeLayoutTileTraining,
      'help' => t.homeLayoutTileHelp,
      _ => key,
    };
  }

  /// The line under the title as the app shows it, when the admin wrote one
  /// or the service has sub-services to name.
  String? subtitle(BuildContext context, HomeLayoutItem item) {
    if (item.subtitle case final own?) return context.local(own);
    final subs = services[item.key]?.subServices ?? const <SubService>[];
    if (app == HomeApp.partner || subs.isEmpty) return null;
    return subs.take(3).map((s) => context.local(s.name)).join(', ');
  }

  /// The tile's illustration as the app draws it.
  Widget art(String key) {
    final slot = 'partner.home.$key';
    return switch (services[key]) {
      _ when app == HomeApp.partner && paoArtworkSlots.containsKey(slot) =>
        ScopedArtwork(slot),
      final Service s when app == HomeApp.customer => PaoIconTile.service(
        iconKey: s.iconKey,
        iconUrl: s.iconUrl,
      ),
      // A service unpublished since the layout was saved, or a screen this
      // admin build does not know yet.
      _ => const Icon(Icons.hide_source_outlined),
    };
  }

  /// The badge's words, translated as the app would.
  String? badgeText(BuildContext context, HomeBadge? badge) {
    if (badge == null) return null;
    final text = badge.text;
    return paoBadgeLabel(
      context,
      badge.kind.value,
      text == null ? '' : context.local(text),
    );
  }
}
