import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_api/pao_api.dart' show HomeTile;
import 'package:pao_core/pao_core.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/features/home/domain/home_repository.dart';
import 'package:pao_partner/l10n/generated/partner_localizations.dart';
import 'package:pao_partner/shared/formats.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Where each partner tile leads and what it is called (M15).
final Map<String, (String, String Function(PartnerL10n))> partnerTiles = {
  'earnings': (Routes.earnings, (t) => t.homeTileEarnings),
  'jobs': (Routes.jobs, (t) => t.homeTileJobs),
  'documents': (Routes.profilePage('documents'), (t) => t.homeTileDocuments),
  'schedule': (Routes.orders, (t) => t.homeTileSchedule),
  'ratings': (Routes.profilePage('reviews'), (t) => t.homeTileRatings),
  'training': (Routes.profilePage('level'), (t) => t.homeTileTraining),
  'help': (Routes.profilePage('help'), (t) => t.homeTileHelp),
};

/// The partner home bento (M15): the admin's tiles, then "All".
class PartnerBento extends StatelessWidget {
  /// Creates the bento of [tiles]; empty shows the seeded order.
  const PartnerBento({
    required this.tiles,
    this.subtitles = const {},
    super.key,
  });

  /// The admin's tiles, largest first.
  final List<HomeTile> tiles;

  /// The live line under a tile's title, by tile key, shown when the admin
  /// wrote none.
  final Map<String, String> subtitles;

  @override
  Widget build(BuildContext context) => PaoBento(
    tiles: [
      for (final t in tiles.isEmpty ? defaultTiles : tiles)
        if (partnerTiles[t.key] case (final route, final title))
          PaoBentoTile(
            size: PaoBentoSize.values.byName(t.size.value),
            title: t.title == null ? title(context.t) : context.local(t.title!),
            subtitle: t.subtitle == null
                ? subtitles[t.key]
                : context.local(t.subtitle!),
            badge: switch (t.badge) {
              final b? => paoBadgeLabel(
                context,
                b.kind.value,
                b.text == null ? '' : context.local(b.text!),
              ),
              null => null,
            },
            art: ScopedArtwork('partner.home.${t.key}'),
            onTap: () => context.push(route),
          ),
    ],
    all: PaoBentoTile(
      size: PaoBentoSize.small,
      title: PaoL10n.of(context).homeAll,
      art: const Icon(Icons.apps_rounded),
      onTap: () => context.push(Routes.profile),
    ),
  );
}
