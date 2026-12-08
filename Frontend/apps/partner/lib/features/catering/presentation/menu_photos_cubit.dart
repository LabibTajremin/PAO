import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/features/catering/domain/catering_repository.dart';

/// The menu photos (M39).
class MenuPhotosState {
  /// Creates the state.
  const MenuPhotosState({
    this.view = const ViewLoading(),
    this.uploading = 0,
    this.failure,
  });

  /// The photos with their review status.
  final ViewState<List<MenuPhoto>> view;

  /// Photos being uploaded now.
  final int uploading;

  /// Why the last change failed.
  final AppFailure? failure;

  MenuPhotosState _with({
    ViewState<List<MenuPhoto>>? view,
    int? uploading,
    AppFailure? failure,
  }) => MenuPhotosState(
    view: view ?? this.view,
    uploading: uploading ?? this.uploading,
    failure: failure,
  );
}

/// Lists, adds and removes menu photos; each new photo goes for review.
class MenuPhotosCubit extends Cubit<MenuPhotosState> {
  /// Creates the cubit.
  MenuPhotosCubit(this._repo) : super(const MenuPhotosState());

  final CateringRepository _repo;

  /// Loads the photos.
  Future<void> load() async {
    emit(const MenuPhotosState());
    try {
      emit(state._with(view: ViewData(await _repo.photos())));
    } on Object catch (e) {
      emit(state._with(view: ViewFailure(AppFailure.from(e))));
    }
  }

  /// Uploads [bytes] and sends it for review; null when nothing was picked.
  Future<void> add(Uint8List? bytes) async {
    if (bytes == null) return;
    emit(state._with(uploading: state.uploading + 1));
    try {
      final id = await _repo.upload(bytes);
      final list = await _repo.add([id]);
      _done(ViewData(list), null);
    } on Object catch (e) {
      _done(null, AppFailure.from(e));
    }
  }

  /// Removes photo [id].
  Future<void> remove(String id) async {
    try {
      emit(state._with(view: ViewData(await _repo.remove(id))));
    } on Object catch (e) {
      emit(state._with(failure: AppFailure.from(e)));
    }
  }

  void _done(ViewState<List<MenuPhoto>>? view, AppFailure? failure) {
    if (isClosed) return;
    emit(
      state._with(view: view, uploading: state.uploading - 1, failure: failure),
    );
  }
}
