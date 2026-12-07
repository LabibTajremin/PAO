import 'package:flutter/widgets.dart';
import 'package:pao_l10n/pao_l10n.dart';

/// The words on a home tile badge of [kind] (`promo`, `most_booked`, `new`);
/// any other kind is the admin's own [text].
String paoBadgeLabel(BuildContext context, String kind, [String text = '']) {
  final l10n = PaoL10n.of(context);
  return switch (kind) {
    'promo' => l10n.homeBadgePromo,
    'most_booked' => l10n.homeBadgeMostBooked,
    'new' => l10n.homeBadgeNew,
    _ => text,
  };
}
