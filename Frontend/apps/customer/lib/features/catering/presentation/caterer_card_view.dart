import 'package:flutter/material.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_customer/features/providers/presentation/provider_labels.dart';
import 'package:pao_customer/shared/formats.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// One caterer in the search (C72): menu photo, name, rating, distance and
/// the "from" price of the service.
class CatererCardView extends StatelessWidget {
  /// Creates the card.
  const CatererCardView({
    required this.card,
    required this.fromPaisa,
    required this.onTap,
    super.key,
  });

  /// The caterer.
  final CatererCard card;

  /// The lowest catalog price, in paisa.
  final int? fromPaisa;

  /// Opens the caterer; null on the caterer page itself.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final from = fromPaisa;
    final rating = card.rating.toStringAsFixed(1);
    return Padding(
      padding: const EdgeInsets.only(bottom: PaoSpace.md),
      child: PaoCard(
        onTap: onTap,
        child: Row(
          children: [
            _Photo(url: card.photoUrl, name: card.name),
            const SizedBox(width: PaoSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: PaoSpace.xs,
                children: [
                  Text(card.name, style: text.titleMedium),
                  Text(
                    [
                      '★ $rating (${context.count(card.ratingCount)})',
                      distanceText(context.t, card.distanceM, context.lang),
                    ].join(' · '),
                    style: text.bodySmall,
                  ),
                  if (from != null)
                    Text(
                      context.t.cateringFrom(
                        formatMoney(from, locale: context.lang),
                      ),
                      style: text.titleSmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.name});

  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) {
    final u = url;
    final avatar = PaoAvatar(name: name, size: 72);
    if (u == null) return avatar;
    return ClipRRect(
      borderRadius: BorderRadius.circular(PaoRadius.sm),
      child: Image.network(
        u,
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => avatar,
      ),
    );
  }
}
