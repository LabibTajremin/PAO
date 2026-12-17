import 'package:flutter/material.dart';
import 'package:pao_admin/features/illustrations/domain/illustration_target.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_admin/shared/no_match.dart';
import 'package:pao_ui/pao_ui.dart';

/// Every catalog item with the illustration the apps draw now, filtered by a
/// search box.
class IllustrationList extends StatefulWidget {
  /// Creates the list.
  const IllustrationList({
    required this.targets,
    required this.selectedId,
    required this.onSelect,
    super.key,
  });

  /// Every item, in catalog order.
  final List<IllustrationTarget> targets;

  /// The row being edited, if any.
  final String? selectedId;

  /// Called when a row is picked.
  final ValueChanged<IllustrationTarget> onSelect;

  @override
  State<IllustrationList> createState() => _IllustrationListState();
}

class _IllustrationListState extends State<IllustrationList> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.targets.where((t) => t.matches(_query.text)).toList();
    return Column(
      children: [
        PaoTextField(
          label: context.t.illustrationsSearch,
          controller: _query,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: PaoSpace.md),
        Expanded(
          child: shown.isEmpty
              ? const NoMatch()
              : ListView.builder(
                  itemCount: shown.length,
                  itemBuilder: (context, i) => _Row(
                    target: shown[i],
                    editing: shown[i].id == widget.selectedId,
                    onTap: () => widget.onSelect(shown[i]),
                  ),
                ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.target,
    required this.editing,
    required this.onTap,
  });

  final IllustrationTarget target;
  final bool editing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final level = switch (target.level) {
      IllustrationLevel.category => t.illustrationsCategory,
      IllustrationLevel.service => t.illustrationsService,
      IllustrationLevel.subService => t.illustrationsSubService,
    };
    return Padding(
      padding: EdgeInsets.only(left: target.level.index * PaoSpace.xl),
      child: PaoListRow(
        title: context.local(target.name),
        subtitle: '$level · ${target.iconKey}',
        leading: PaoIconTile.service(
          iconKey: target.iconKey,
          iconUrl: target.iconUrl,
          size: 40,
        ),
        trailing: editing
            ? PaoBadge(label: t.illustrationsEditing, tone: PaoTone.accent)
            : Text(t.illustrationsChange),
        onTap: onTap,
      ),
    );
  }
}
