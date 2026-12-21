import 'package:flutter/material.dart';
import 'package:pao_admin/features/verification/domain/verification_repository.dart';
import 'package:pao_admin/features/verification/presentation/formats.dart';
import 'package:pao_admin/features/verification/presentation/labels.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// The verification sections the reviewer holds, each with its waiting work
/// and "Claim next" (A17, ADR-0047). Tapping a card shows only that section;
/// tapping it again shows them all.
class SectionStrip extends StatefulWidget {
  /// Creates the strip over [repo].
  const SectionStrip({
    required this.repo,
    required this.selected,
    required this.onSelect,
    required this.onClaim,
    super.key,
  });

  /// Where the sections come from.
  final VerificationRepository repo;

  /// The section the queue shows, or null for all of them.
  final ItemType? selected;

  /// Picks a section, or null for all of them.
  final ValueChanged<ItemType?> onSelect;

  /// Claims the next provider of a section.
  final ValueChanged<ItemType> onClaim;

  @override
  State<SectionStrip> createState() => _SectionStripState();
}

class _SectionStripState extends State<SectionStrip> {
  late final Future<List<VerificationSection>> _sections = widget.repo
      .sections();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _sections,
    builder: (context, snapshot) {
      // While loading or after a failure the queue below still works, so
      // the strip simply stays out of the way.
      final sections = snapshot.data;
      if (sections == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: PaoSpace.lg),
        child: sections.isEmpty
            ? Text(context.t.verifySectionsNone)
            : Wrap(
                spacing: PaoSpace.md,
                runSpacing: PaoSpace.md,
                children: [for (final s in sections) _card(s)],
              ),
      );
    },
  );

  Widget _card(VerificationSection s) {
    final selected = widget.selected == s.itemType;
    return _SectionCard(
      section: s,
      selected: selected,
      onTap: () => widget.onSelect(selected ? null : s.itemType),
      onClaim: () => widget.onClaim(s.itemType),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.section,
    required this.selected,
    required this.onTap,
    required this.onClaim,
  });

  final VerificationSection section;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final muted = TextStyle(color: context.pao.inkMuted);
    final oldest = section.oldestSubmittedAt;
    return SizedBox(
      width: 230,
      child: PaoCard(
        highlighted: selected,
        onTap: onTap,
        padding: const EdgeInsets.all(PaoSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              itemLabel(t, section.itemType),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            _Assignee(section.reviewers),
            const SizedBox(height: PaoSpace.xs),
            Text(t.verifySectionWaiting(section.pending)),
            Text(t.verifySectionFree(section.unclaimed), style: muted),
            if (oldest != null)
              // The year is noise in a waiting queue and pushed the time
              // onto a second line in the 230 px card (DSN-0030).
              Text(
                t.verifySectionOldest(context.when(oldest, 'd MMM, h:mm a')),
                style: muted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: PaoSpace.md),
            PaoButton(
              label: t.verifyClaimNext,
              variant: PaoButtonVariant.soft,
              expand: false,
              onPressed: section.unclaimed == 0 ? null : onClaim,
            ),
          ],
        ),
      ),
    );
  }
}

/// Who the section is assigned to; "Unassigned" in red so a section no one
/// covers stands out before its queue grows.
class _Assignee extends StatelessWidget {
  const _Assignee(this.reviewers);

  final List<SectionReviewer> reviewers;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final none = reviewers.isEmpty;
    final color = none ? context.pao.dangerInk : context.pao.inkMuted;
    return Row(
      children: [
        Icon(
          none ? Icons.person_off_outlined : Icons.person_outline,
          size: 16,
          color: color,
        ),
        const SizedBox(width: PaoSpace.xs),
        Expanded(
          child: Text(
            none
                ? t.verifySectionUnassigned
                : t.verifySectionReviewers(
                    reviewers.first.name,
                    reviewers.length - 1,
                  ),
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
