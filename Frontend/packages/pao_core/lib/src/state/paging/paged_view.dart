import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_core/src/appearance/look_scope.dart';
import 'package:pao_core/src/state/paging/paged_cubit.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// A scrolling list over the nearest [PagedCubit]: skeletons, a retryable
/// error or [empty] before the first rows, then the rows and "load more".
class PagedView<T> extends StatelessWidget {
  /// Creates the list; [header] scrolls above the rows.
  const PagedView({
    required this.itemBuilder,
    required this.empty,
    this.header = const [],
    this.where,
    this.groupOf,
    super.key,
  });

  /// Builds one row.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Shown when the list has no rows.
  final Widget empty;

  /// Widgets above the rows.
  final List<Widget> header;

  /// Keeps only the loaded rows it accepts, e.g. one category's.
  final bool Function(T item)? where;

  /// The heading a row goes under; rows are gathered under their heading in
  /// the order the headings first appear.
  final String Function(T item)? groupOf;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PagedCubit<T>, PagedState<T>>(
        builder: (context, s) => PaoEntranceGroup(
          child: ListView(
            padding: const EdgeInsets.all(PaoSpace.lg),
            children: [
              ...header,
              if (s.items.isEmpty)
                _first(context, s)
              else ...[
                ..._rows(context, s.items),
                _footer(context, s),
              ],
            ],
          ),
        ),
      );

  List<Widget> _rows(BuildContext context, List<T> items) {
    final kept = [
      for (final item in items)
        if (where?.call(item) ?? true) item,
    ];
    final group = groupOf;
    final groups = <String, List<T>>{};
    for (final item in kept) {
      (groups[group == null ? '' : group(item)] ??= []).add(item);
    }
    var i = 0;
    return [
      for (final MapEntry(:key, :value) in groups.entries) ...[
        if (group != null) _Heading(key),
        for (final item in value)
          PaoEntrance(index: i++, child: itemBuilder(context, item)),
      ],
    ];
  }

  Widget _first(BuildContext context, PagedState<T> s) {
    final common = PaoL10n.of(context);
    if (s.loading) return PaoSkeletonList(semanticLabel: common.loading);
    if (s.failure == null) return empty;
    return PaoErrorState(
      title: failureTitle(common, s.failure!.code),
      message: failureMessage(common, s.failure!.code),
      onRetry: context.read<PagedCubit<T>>().load,
      retryLabel: common.actionRetry,
      illustration: failureArtwork(s.failure),
    );
  }

  Widget _footer(BuildContext context, PagedState<T> s) {
    if (s.loading) {
      return const Padding(
        padding: EdgeInsets.all(PaoSpace.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (s.next == null) return const SizedBox.shrink();
    final common = PaoL10n.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: PaoSpace.md),
      child: Column(
        children: [
          if (s.failure != null)
            Text(
              failureMessage(common, s.failure!.code),
              style: const TextStyle(color: PaoColors.danger),
            ),
          PaoButton(
            label: common.actionLoadMore,
            variant: PaoButtonVariant.soft,
            onPressed: context.read<PagedCubit<T>>().more,
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: PaoSpace.md, bottom: PaoSpace.sm),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    ),
  );
}
