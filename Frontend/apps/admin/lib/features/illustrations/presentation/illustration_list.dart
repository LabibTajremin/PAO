import 'package:flutter/material.dart';
import 'package:pao_admin/features/illustrations/domain/illustration_target.dart';
import 'package:pao_admin/features/illustrations/presentation/illustration_library.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_admin/shared/no_match.dart';
import 'package:pao_ui/pao_ui.dart';

/// Two tabs: every catalog item with the illustration the apps draw now,
/// narrowed by search and level, and the library of illustrations with how
/// often each is used. Opening one from the library searches the catalog for
/// it.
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

enum _Tab { catalog, library }

class _IllustrationListState extends State<IllustrationList> {
  final _query = TextEditingController();
  _Tab _tab = _Tab.catalog;
  IllustrationLevel? _level;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PaoSegmented<_Tab>(
          segments: {
            _Tab.catalog: t.illustrationsTabCatalog(widget.targets.length),
            _Tab.library: t.illustrationsTabLibrary(paoServicePaintings.length),
          },
          selected: _tab,
          onChanged: (tab) => setState(() => _tab = tab),
        ),
        const SizedBox(height: PaoSpace.md),
        Expanded(
          child: _tab == _Tab.library
              ? IllustrationLibrary(targets: widget.targets, onOpen: _open)
              : _catalog(context),
        ),
      ],
    );
  }

  void _open(String key) => setState(() {
    _query.text = key;
    _level = null;
    _tab = _Tab.catalog;
  });

  Widget _catalog(BuildContext context) {
    final shown = widget.targets
        .where((t) => _level == null || t.level == _level)
        .where((t) => t.matches(_query.text))
        .toList();
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: PaoTextField(
                label: context.t.illustrationsSearch,
                controller: _query,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: PaoSpace.md),
            _LevelFilter(
              level: _level,
              onChanged: (l) => setState(() => _level = l),
            ),
          ],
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

/// The catalog level the list shows, or every level.
class _LevelFilter extends StatelessWidget {
  const _LevelFilter({required this.level, required this.onChanged});

  final IllustrationLevel? level;
  final ValueChanged<IllustrationLevel?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButton<IllustrationLevel?>(
    value: level,
    underline: const SizedBox.shrink(),
    onChanged: onChanged,
    items: [
      DropdownMenuItem(child: Text(context.t.illustrationsAllLevels)),
      for (final l in IllustrationLevel.values)
        DropdownMenuItem(value: l, child: Text(_levelLabel(context, l))),
    ],
  );
}

String _levelLabel(BuildContext context, IllustrationLevel level) =>
    switch (level) {
      IllustrationLevel.category => context.t.illustrationsCategory,
      IllustrationLevel.service => context.t.illustrationsService,
      IllustrationLevel.subService => context.t.illustrationsSubService,
    };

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
    final level = _levelLabel(context, target.level);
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
