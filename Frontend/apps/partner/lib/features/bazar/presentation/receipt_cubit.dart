import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/features/bazar/domain/shopping_repository.dart';
import 'package:pao_partner/features/licences/presentation/licence_form_cubit.dart'
    show LicencePhoto;

/// The receipt form: amount and one to five photos.
class ReceiptState {
  /// Creates the state.
  const ReceiptState({
    this.photos = const [],
    this.amountPaisa,
    this.saving = false,
    this.done = false,
    this.failure,
  });

  /// Photos in the order they were added.
  final List<LicencePhoto> photos;

  /// The typed amount in paisa; null when not a number.
  final int? amountPaisa;

  /// Whether the receipt is being sent.
  final bool saving;

  /// Whether the receipt was recorded.
  final bool done;

  /// Why the last step failed.
  final AppFailure? failure;

  /// The most photos one receipt takes.
  static const maxPhotos = 5;

  /// Whether the amount is outside ৳1 to [budgetPaisa].
  bool badAmount(int budgetPaisa) {
    final a = amountPaisa;
    return a != null && (a < 100 || a > budgetPaisa);
  }

  /// The input to send, or null while the form is incomplete.
  ShoppingReceiptInput? input(int budgetPaisa) {
    final ids = [for (final p in photos) p.mediaId];
    if (amountPaisa == null || badAmount(budgetPaisa) || ids.isEmpty) {
      return null;
    }
    if (ids.contains(null)) return null;
    return ShoppingReceiptInput(
      amountPaisa: amountPaisa!,
      mediaIds: {for (final id in ids) id!},
    );
  }

  ReceiptState _with({
    List<LicencePhoto>? photos,
    int? Function()? amount,
    bool saving = false,
    bool done = false,
    AppFailure? failure,
  }) => ReceiptState(
    photos: photos ?? this.photos,
    amountPaisa: amount == null ? amountPaisa : amount(),
    saving: saving,
    done: done,
    failure: failure,
  );
}

/// Uploads receipt photos as they are taken and records the receipt.
class ReceiptCubit extends Cubit<ReceiptState> {
  /// Creates the cubit for job [bookingId].
  ReceiptCubit(this._repo, this.bookingId) : super(const ReceiptState());

  final ShoppingRepository _repo;

  /// The job.
  final String bookingId;

  /// Sets the amount from typed taka [text].
  void amount(String text) {
    final taka = int.tryParse(text.trim());
    emit(state._with(amount: () => taka == null ? null : taka * 100));
  }

  /// Adds [bytes] and uploads it; null when nothing was picked.
  Future<void> add(Uint8List? bytes) async {
    if (bytes == null || state.photos.length >= ReceiptState.maxPhotos) return;
    final photo = (bytes: bytes, mediaId: null, failure: null);
    emit(state._with(photos: [...state.photos, photo]));
    await _upload(bytes);
  }

  /// Uploads photo [index] again after a failure.
  Future<void> retry(int index) => _upload(state.photos[index].bytes);

  /// Removes photo [index].
  void remove(int index) =>
      emit(state._with(photos: [...state.photos]..removeAt(index)));

  /// Records the receipt when the form is complete for [budgetPaisa].
  Future<void> save(int budgetPaisa) async {
    final input = state.input(budgetPaisa);
    if (input == null) return;
    emit(state._with(saving: true));
    try {
      await _repo.receipt(bookingId, input);
      emit(state._with(done: true));
    } on Object catch (e) {
      emit(state._with(failure: AppFailure.from(e)));
    }
  }

  // Photos are found by their bytes, so a removal during an upload cannot
  // put the result on the wrong photo.
  Future<void> _upload(Uint8List bytes) async {
    _set(bytes, (bytes: bytes, mediaId: null, failure: null));
    try {
      final id = await _repo.upload(bytes);
      _set(bytes, (bytes: bytes, mediaId: id, failure: null));
    } on Object catch (e) {
      _set(bytes, (bytes: bytes, mediaId: null, failure: AppFailure.from(e)));
    }
  }

  void _set(Uint8List bytes, LicencePhoto photo) {
    if (isClosed) return;
    final i = state.photos.indexWhere((p) => identical(p.bytes, bytes));
    if (i < 0) return;
    emit(state._with(photos: [...state.photos]..[i] = photo));
  }
}
