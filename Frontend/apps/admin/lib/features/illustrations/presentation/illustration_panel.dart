import 'package:flutter/material.dart';
import 'package:pao_admin/features/catalog/presentation/icon_picker.dart';
import 'package:pao_admin/features/illustrations/domain/illustration_target.dart';
import 'package:pao_admin/features/illustrations/presentation/illustration_preview.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The selected row: its live illustration beside the new pick, the actions,
/// and the app preview.
class IllustrationPanel extends StatelessWidget {
  /// Creates the panel.
  const IllustrationPanel({
    required this.targets,
    required this.selected,
    required this.pending,
    required this.saving,
    required this.failure,
    required this.onChoose,
    required this.onCancel,
    required this.onPublish,
    super.key,
  });

  /// Every item, for the preview's neighbours.
  final List<IllustrationTarget> targets;

  /// The row being edited; null shows a hint.
  final IllustrationTarget? selected;

  /// The unpublished pick.
  final IconPick? pending;

  /// Whether a save is running.
  final bool saving;

  /// Why the last save failed.
  final String? failure;

  /// Opens the picker.
  final VoidCallback onChoose;

  /// Drops the pick.
  final VoidCallback onCancel;

  /// Publishes the pick.
  final VoidCallback? onPublish;

  @override
  Widget build(BuildContext context) {
    final target = selected;
    if (target == null) {
      return PaoCard(child: Text(context.t.illustrationsPickRow));
    }
    final t = context.t;
    final pick = pending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PaoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _Labelled(t.illustrationsCurrent, _tile(target, null)),
                  const Icon(Icons.arrow_forward),
                  _Labelled(t.illustrationsNew, _tile(target, pick)),
                ],
              ),
              const SizedBox(height: PaoSpace.lg),
              PaoButton(
                label: t.illustrationsChoose,
                icon: Icons.image_outlined,
                variant: PaoButtonVariant.outline,
                onPressed: onChoose,
              ),
              if (failure != null) ...[
                const SizedBox(height: PaoSpace.md),
                Text(failure!, style: TextStyle(color: context.pao.dangerInk)),
              ],
              const SizedBox(height: PaoSpace.md),
              Row(
                children: [
                  Expanded(
                    child: PaoButton(
                      label: context.common.actionCancel,
                      variant: PaoButtonVariant.outline,
                      onPressed: pick == null ? null : onCancel,
                    ),
                  ),
                  const SizedBox(width: PaoSpace.md),
                  Expanded(
                    child: PaoButton(
                      label: t.illustrationsPublish,
                      loading: saving,
                      onPressed: pick == null ? null : onPublish,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: PaoSpace.lg),
        IllustrationPreview(targets: targets, selected: target, pending: pick),
      ],
    );
  }

  Widget _tile(IllustrationTarget target, IconPick? pick) =>
      PaoIconTile.service(
        iconKey: pick?.key ?? target.iconKey,
        iconUrl: pick == null ? target.iconUrl : pick.url,
        size: 96,
      );
}

class _Labelled extends StatelessWidget {
  const _Labelled(this.label, this.child);

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        child,
        const SizedBox(height: PaoSpace.sm),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    ),
  );
}
