import 'package:flutter/material.dart';
import 'package:pao_admin/features/catalog/presentation/icon_picker.dart';
import 'package:pao_admin/features/illustrations/domain/illustration_target.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The selected item among its neighbours as the customer app lists them,
/// with the unpublished pick drawn in place.
class IllustrationPreview extends StatelessWidget {
  /// Creates the preview.
  const IllustrationPreview({
    required this.targets,
    required this.selected,
    required this.pending,
    super.key,
  });

  /// Every item.
  final List<IllustrationTarget> targets;

  /// The item being edited.
  final IllustrationTarget selected;

  /// The unpublished pick, if any.
  final IconPick? pending;

  @override
  Widget build(BuildContext context) {
    final rows = targets.where(
      (t) => t.level == selected.level && t.parentId == selected.parentId,
    );
    return PaoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.t.illustrationsPreview,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (pending != null)
                PaoBadge(
                  label: context.t.illustrationsNotLive,
                  tone: PaoTone.warning,
                ),
            ],
          ),
          const SizedBox(height: PaoSpace.md),
          for (final t in rows) _row(context, t),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, IllustrationTarget t) {
    final pick = t.id == selected.id ? pending : null;
    return PaoListRow(
      title: context.local(t.name),
      leading: PaoIconTile.service(
        iconKey: pick?.key ?? t.iconKey,
        iconUrl: pick == null ? t.iconUrl : pick.url,
        size: 44,
      ),
    );
  }
}
