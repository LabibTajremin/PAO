import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/features/catalog/presentation/icon_picker.dart';
import 'package:pao_admin/features/illustrations/domain/illustration_target.dart';
import 'package:pao_admin/features/illustrations/presentation/illustration_list.dart';
import 'package:pao_admin/features/illustrations/presentation/illustration_panel.dart';
import 'package:pao_admin/features/illustrations/presentation/illustrations_cubit.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// Width of the side panel, close to a phone's so the preview reads true.
const _panelWidth = 380.0;

/// The catalog list beside the panel for the selected row. The new pick stays
/// in the preview until the admin publishes it.
class IllustrationsEditor extends StatefulWidget {
  /// Creates the editor.
  const IllustrationsEditor({
    required this.tree,
    required this.pick,
    super.key,
  });

  /// The catalog as saved.
  final CatalogTree tree;

  /// Opens the library and upload picker.
  final Future<IconPick?> Function() pick;

  @override
  State<IllustrationsEditor> createState() => _IllustrationsEditorState();
}

class _IllustrationsEditorState extends State<IllustrationsEditor> {
  String? _selectedId;
  IconPick? _pending;
  AppFailure? _failure;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final targets = illustrationTargets(widget.tree);
    final selected = targets.where((t) => t.id == _selectedId).firstOrNull;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: IllustrationList(
            targets: targets,
            selectedId: _selectedId,
            onSelect: (t) => setState(() {
              _selectedId = t.id;
              _pending = null;
              _failure = null;
            }),
          ),
        ),
        const SizedBox(width: PaoSpace.xl),
        SizedBox(
          width: _panelWidth,
          child: SingleChildScrollView(
            child: IllustrationPanel(
              targets: targets,
              selected: selected,
              pending: _pending,
              saving: _saving,
              failure: context.failureText(_failure),
              onChoose: _choose,
              onCancel: () => setState(() => _pending = null),
              onPublish: selected == null ? null : () => _publish(selected),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _choose() async {
    final pick = await widget.pick();
    if (pick != null && mounted) setState(() => _pending = pick);
  }

  Future<void> _publish(IllustrationTarget target) async {
    setState(() => _saving = true);
    final failure = await context.read<IllustrationsCubit>().save(
      widget.tree,
      target,
      _pending!,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _failure = failure;
      if (failure == null) _pending = null;
    });
    if (failure == null) showDone(context, context.t.illustrationsSaved);
  }
}
