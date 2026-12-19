import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_customer/app/routes.dart';
import 'package:pao_customer/shared/formats.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The services bento on home (C07): the admin's tiles, then "All".
class ServiceBento extends StatelessWidget {
  /// Creates the bento of [tiles] over the services in [categories].
  const ServiceBento({
    required this.tiles,
    required this.categories,
    super.key,
  });

  /// The admin's tiles, largest first.
  final List<HomeTile> tiles;

  /// The published catalog the tiles point into.
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    final services = {
      for (final c in categories)
        for (final s in c.services) s.id: s,
    };
    return PaoBento(
      tiles: [
        for (final t in tiles)
          if (services[t.key] case final Service s) _tile(context, t, s),
      ],
      all: PaoBentoTile(
        size: PaoBentoSize.small,
        title: PaoL10n.of(context).homeAll,
        art: const Icon(Icons.apps_rounded),
        onTap: () => context.push(Routes.services),
      ),
    );
  }

  PaoBentoTile _tile(BuildContext context, HomeTile t, Service s) {
    final badge = t.badge;
    final text = badge?.text;
    return PaoBentoTile(
      size: PaoBentoSize.values.byName(t.size.value),
      title: context.local(t.title ?? s.name),
      subtitle: switch (t.subtitle) {
        final text? => context.local(text),
        null => _subtitle(context, s),
      },
      badge: badge == null
          ? null
          : paoBadgeLabel(
              context,
              badge.kind.value,
              text == null ? '' : context.local(text),
            ),
      art: PaoHero(
        tag: PaoHero.service(s.id),
        child: PaoIconTile.service(iconKey: s.iconKey, iconUrl: s.iconUrl),
      ),
      onTap: () => context.push(Routes.serviceOf(s.id)),
    );
  }

  // The first few sub-services say what the service covers, as drawn in C07.
  String? _subtitle(BuildContext context, Service s) {
    final subs = s.subServices ?? const <SubService>[];
    if (subs.isEmpty) return null;
    return subs.take(3).map((x) => context.local(x.name)).join(', ');
  }
}
