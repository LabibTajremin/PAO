import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/features/home_layout/presentation/home_layout_cubit.dart';
import 'package:pao_admin/features/home_layout/presentation/home_tiles.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The home grid as the app will draw it, from the unsaved order, so admins
/// see a change before they save it.
class HomePreview extends StatelessWidget {
  /// Creates the preview of [state].
  const HomePreview({required this.state, super.key});

  /// The layout being edited.
  final HomeLayoutState state;

  @override
  Widget build(BuildContext context) {
    final shown = state.items!.where((i) => i.visible).take(homeTileRoom);
    final cubit = context.read<HomeLayoutCubit>();
    final text = Theme.of(context).textTheme;
    return PaoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.t.homeLayoutPreview,
                  style: text.titleMedium,
                ),
              ),
              PaoBadge(label: context.t.homeLayoutLive, tone: PaoTone.success),
            ],
          ),
          Text(
            context.t.homeLayoutPreviewBody,
            style: text.bodySmall?.copyWith(color: context.pao.inkMuted),
          ),
          const SizedBox(height: PaoSpace.lg),
          PaoBento(
            tiles: [
              for (final (place, item) in shown.indexed)
                PaoBentoTile(
                  size: shownSize(item, place)!,
                  title: state.title(context, item),
                  subtitle: state.subtitle(context, item),
                  art: state.art(item.key),
                  badge: state.badgeText(context, item.badge),
                ),
            ],
            all: PaoBentoTile(
              size: PaoBentoSize.small,
              title: context.common.homeAll,
              art: const Icon(Icons.apps_rounded),
            ),
          ),
          const SizedBox(height: PaoSpace.lg),
          Row(
            children: [
              Expanded(
                child: PaoButton(
                  label: context.t.homeLayoutReset,
                  variant: PaoButtonVariant.soft,
                  onPressed: state.dirty && !state.saving
                      ? () => cubit.open(state.app)
                      : null,
                ),
              ),
              const SizedBox(width: PaoSpace.md),
              Expanded(
                flex: 2,
                child: PaoButton(
                  label: context.t.homeLayoutPublish,
                  loading: state.saving,
                  onPressed: state.dirty ? () => publish(context, cubit) : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Saves the order so every app shows it, then says so.
Future<void> publish(BuildContext context, HomeLayoutCubit cubit) async {
  final failure = await cubit.save();
  if (failure == null && context.mounted) {
    showDone(context, context.t.homeLayoutSaved);
  }
}
