import 'package:flutter/material.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_customer/shared/formats.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// One inbox entry (C75): a message, or an offer with its code, discount,
/// end date and "Use offer".
class InboxTile extends StatelessWidget {
  /// Creates the tile for [message].
  const InboxTile({
    required this.message,
    required this.onTap,
    required this.onUse,
    required this.now,
    super.key,
  });

  /// The entry.
  final InboxMessage message;

  /// Opens it, which marks it read.
  final VoidCallback onTap;

  /// Copies the offer's code and goes to the services.
  final VoidCallback onUse;

  /// The time to judge expiry against.
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final m = message;
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: m.read ? null : context.t.inboxUnread,
      child: PaoCard(
        highlighted: !m.read,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(context, text),
            const SizedBox(height: PaoSpace.xs),
            Text(m.body, style: text.bodyMedium),
            if (m.kind == InboxKind.offer) ...[
              const SizedBox(height: PaoSpace.sm),
              _offer(context, text),
            ],
          ],
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, TextTheme text) => Row(
    children: [
      Icon(
        message.kind == InboxKind.offer
            ? Icons.local_offer_outlined
            : Icons.mail_outline,
        color: context.pao.action,
      ),
      const SizedBox(width: PaoSpace.sm),
      Expanded(child: Text(message.title, style: text.titleSmall)),
      if (!message.read)
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.pao.dangerInk,
            shape: BoxShape.circle,
          ),
          child: const SizedBox.square(dimension: 8),
        ),
    ],
  );

  Widget _offer(BuildContext context, TextTheme text) {
    final m = message;
    final ends = m.expiresAt;
    final expired = ends != null && !ends.isAfter(now);
    final cap = m.discountCapPaisa;
    final lang = Localizations.localeOf(context).languageCode;
    final facts = Wrap(
      spacing: PaoSpace.sm,
      runSpacing: PaoSpace.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        PaoBadge(label: m.code ?? '', tone: PaoTone.accent),
        Text(
          [
            context.t.inboxOff(m.discountPercent ?? 0),
            if (cap != null)
              context.t.inboxUpTo(formatMoney(cap, locale: lang)),
          ].join(' · '),
          style: text.labelLarge,
        ),
        if (ends != null)
          Text(
            expired
                ? context.t.inboxExpired
                : context.t.inboxValidUntil(context.when(ends, 'd MMM')),
            style: text.bodySmall,
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        facts,
        const SizedBox(height: PaoSpace.sm),
        PaoButton(
          label: context.t.inboxUseOffer,
          onPressed: expired ? null : onUse,
          variant: PaoButtonVariant.soft,
          icon: Icons.content_copy,
        ),
      ],
    );
  }
}
