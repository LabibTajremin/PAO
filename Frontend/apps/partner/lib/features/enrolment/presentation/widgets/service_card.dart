import 'package:flutter/material.dart';
import 'package:pao_partner/features/enrolment/domain/enrolment.dart';
import 'package:pao_ui/pao_ui.dart';

/// One service on the enrolment services step (M08, item 30): its painting,
/// its name and a check that fills in when picked.
class ServiceCard extends StatelessWidget {
  /// Creates the card.
  const ServiceCard({
    required this.option,
    required this.selected,
    required this.onTap,
    super.key,
  });

  /// The service.
  final ServiceOption option;

  /// Whether the partner picked it.
  final bool selected;

  /// Picks or drops it.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pao;
    final language = Localizations.localeOf(context).languageCode;
    return Semantics(
      selected: selected,
      button: true,
      child: PaoCard(
        highlighted: selected,
        onTap: onTap,
        padding: const EdgeInsets.all(PaoSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PaoIconTile.service(
                  iconKey: option.iconKey,
                  iconUrl: option.iconUrl,
                  size: 56,
                ),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? c.action : c.hairline,
                ),
              ],
            ),
            const SizedBox(height: PaoSpace.sm),
            Text(
              option.name(language),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}
