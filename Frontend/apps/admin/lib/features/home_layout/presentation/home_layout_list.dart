import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/features/home_layout/presentation/badge_picker.dart';
import 'package:pao_admin/features/home_layout/presentation/card_size_picker.dart';
import 'package:pao_admin/features/home_layout/presentation/home_layout_cubit.dart';
import 'package:pao_admin/features/home_layout/presentation/home_tiles.dart';
import 'package:pao_admin/features/home_layout/presentation/tile_text_dialog.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// Every tile of the app in order: drag to reorder, switch on or off, badge.
class HomeLayoutList extends StatelessWidget {
  /// Creates the list of [state]'s tiles.
  const HomeLayoutList({required this.state, super.key});

  /// The layout being edited.
  final HomeLayoutState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeLayoutCubit>();
    final items = state.items!;
    final places = homePlaces(items);
    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      itemCount: items.length,
      onReorderItem: cubit.move,
      itemBuilder: (context, i) => Padding(
        key: ValueKey(items[i].key),
        padding: const EdgeInsets.only(bottom: PaoSpace.sm),
        child: _Row(state: state, index: i, place: places[i]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.state, required this.index, required this.place});

  final HomeLayoutState state;
  final int index;
  final int? place;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeLayoutCubit>();
    final item = state.items![index];
    return PaoCard(
      padding: const EdgeInsets.symmetric(
        horizontal: PaoSpace.md,
        vertical: PaoSpace.sm,
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: const Icon(Icons.drag_indicator),
          ),
          const SizedBox(width: PaoSpace.sm),
          SizedBox.square(
            dimension: 36,
            // A fixed square first, so painted art (an AspectRatio) and icons
            // both scale to the box.
            child: FittedBox(
              child: SizedBox.square(dimension: 64, child: state.art(item.key)),
            ),
          ),
          const SizedBox(width: PaoSpace.md),
          Expanded(child: _name(context, item, cubit)),
          TileTextButton(
            item: item,
            onChanged: (text) => cubit.text(index, text),
          ),
          Tooltip(
            message: context.t.homeLayoutShown,
            child: Switch(
              value: item.visible,
              onChanged: (on) => cubit.show(index, visible: on),
            ),
          ),
        ],
      ),
    );
  }

  Widget _name(
    BuildContext context,
    HomeLayoutItem item,
    HomeLayoutCubit cubit,
  ) {
    final t = context.t;
    final where = switch (place) {
      null => t.homeLayoutHidden,
      final int p when homeTileSize(p) == null => t.homeLayoutOverflow,
      final int p => t.homeLayoutPlace('${p + 1}'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(state.title(context, item)),
        Text(
          where,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.pao.inkMuted),
        ),
        // Badge and card size sit under the name so the row fits the list
        // beside the preview at any window width.
        Wrap(
          spacing: PaoSpace.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            BadgePicker(
              badge: item.badge,
              onChanged: (badge) => cubit.badge(index, badge),
            ),
            CardSizePicker(
              item: item,
              place: place,
              onChanged: (size) => cubit.size(index, size),
            ),
          ],
        ),
      ],
    );
  }
}
