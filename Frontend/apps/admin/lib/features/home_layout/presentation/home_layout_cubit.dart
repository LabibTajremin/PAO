import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/features/home_layout/domain/home_layout_repository.dart';
import 'package:pao_admin/features/home_layout/presentation/tile_text_dialog.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';

/// The layout being edited: the saved one until the admin changes it.
class HomeLayoutState {
  /// Creates the state.
  const HomeLayoutState({
    required this.app,
    this.items,
    this.services = const {},
    this.failure,
    this.saving = false,
    this.dirty = false,
  });

  /// The app whose home is shown.
  final HomeApp app;

  /// The tiles in order; null while loading.
  final List<HomeLayoutItem>? items;

  /// Every service by id, for customer tile names and icons.
  final Map<String, Service> services;

  /// Why loading or saving failed.
  final AppFailure? failure;

  /// Whether a save is running.
  final bool saving;

  /// Whether there are unsaved changes.
  final bool dirty;

  HomeLayoutState _with({
    List<HomeLayoutItem>? items,
    Map<String, Service>? services,
    AppFailure? failure,
    bool saving = false,
    bool dirty = false,
  }) => HomeLayoutState(
    app: app,
    items: items ?? this.items,
    services: services ?? this.services,
    failure: failure,
    saving: saving,
    dirty: dirty,
  );
}

/// Loads an app's home layout, edits it in memory and saves it whole.
class HomeLayoutCubit extends Cubit<HomeLayoutState> {
  /// Creates the cubit; call [open] to start.
  HomeLayoutCubit(this._repo)
    : super(const HomeLayoutState(app: HomeApp.customer));

  final HomeLayoutRepository _repo;

  /// Loads the layout of [app], dropping unsaved changes.
  Future<void> open(HomeApp app) async {
    emit(HomeLayoutState(app: app, services: state.services));
    try {
      final services = state.services.isEmpty && app == HomeApp.customer
          ? {for (final s in await _repo.services()) s.id: s}
          : state.services;
      final items = await _repo.load(app);
      if (!isClosed) emit(state._with(items: items, services: services));
    } on Object catch (e) {
      if (!isClosed) emit(state._with(failure: AppFailure.from(e)));
    }
  }

  /// Moves the tile at [from] so it ends up at [to].
  void move(int from, int to) =>
      _edit((items) => items..insert(to, items.removeAt(from)));

  /// Shows or hides the tile at [index].
  void show(int index, {required bool visible}) => _edit(
    (items) => items..[index] = items[index].copyWith(visible: visible),
  );

  /// Sets or clears the badge of the tile at [index].
  void badge(int index, HomeBadge? badge) => _edit(
    (items) => items
      ..[index] = HomeLayoutItem(
        key: items[index].key,
        visible: items[index].visible,
        badge: badge,
        title: items[index].title,
        subtitle: items[index].subtitle,
        size: items[index].size,
      ),
  );

  /// Sets or clears the admin's own title and line of the tile at [index].
  void text(int index, TileText text) => _edit(
    (items) => items
      ..[index] = HomeLayoutItem(
        key: items[index].key,
        visible: items[index].visible,
        badge: items[index].badge,
        title: text.title,
        subtitle: text.subtitle,
        size: items[index].size,
      ),
  );

  /// Pins the card size of the tile at [index]; null sizes it by place again.
  void size(int index, HomeTileSize? size) => _edit(
    (items) => items
      ..[index] = HomeLayoutItem(
        key: items[index].key,
        visible: items[index].visible,
        badge: items[index].badge,
        title: items[index].title,
        subtitle: items[index].subtitle,
        size: size,
      ),
  );

  /// Saves the whole layout; returns the failure, if any.
  Future<AppFailure?> save() async {
    final items = state.items!;
    emit(state._with(saving: true, dirty: true));
    try {
      final kept = await _repo.save(state.app, items);
      emit(state._with(items: kept));
      return null;
    } on Object catch (e) {
      final failure = AppFailure.from(e);
      emit(state._with(failure: failure, dirty: true));
      return failure;
    }
  }

  void _edit(List<HomeLayoutItem> Function(List<HomeLayoutItem>) change) =>
      emit(state._with(items: change([...state.items!]), dirty: true));
}
