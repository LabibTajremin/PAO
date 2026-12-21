import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/features/licences/domain/licence_repository.dart';

/// One licence photo: kept for preview and retry, uploaded in the background.
typedef LicencePhoto = ({
  Uint8List bytes,
  String? mediaId,
  AppFailure? failure,
});

/// The licence form (M09b).
class LicenceFormState {
  /// Creates the state.
  const LicenceFormState({
    this.photos = const [],
    this.read,
    this.expiresOn,
    this.saving = false,
    this.done = false,
    this.failure,
  });

  /// Photos in the order they were added.
  final List<LicencePhoto> photos;

  /// What the first photo's text gave, to pre-fill the number (item 31).
  final LicenceDetails? read;

  /// The chosen expiry date.
  final DateTime? expiresOn;

  /// Whether the licence is being sent.
  final bool saving;

  /// Whether it was sent.
  final bool done;

  /// Why the last action failed.
  final AppFailure? failure;

  /// Whether every photo is stored.
  bool get uploaded =>
      photos.isNotEmpty && photos.every((p) => p.mediaId != null);

  LicenceFormState _with({
    List<LicencePhoto>? photos,
    LicenceDetails? read,
    DateTime? expiresOn,
    bool saving = false,
    bool done = false,
    AppFailure? failure,
  }) => LicenceFormState(
    photos: photos ?? this.photos,
    read: read ?? this.read,
    expiresOn: expiresOn ?? this.expiresOn,
    saving: saving,
    done: done,
    failure: failure,
  );
}

/// Adds photos, reads the first one on the device and sends the licence.
class LicenceFormCubit extends Cubit<LicenceFormState> {
  /// Creates the cubit; [expiresOn] is the date already on file, if any.
  LicenceFormCubit(this._repo, this._reader, {DateTime? expiresOn})
    : super(LicenceFormState(expiresOn: expiresOn));

  final LicenceRepository _repo;
  final LicenceReader _reader;
  bool _picked = false;

  /// Adds [bytes]; the first photo is also read for the number and expiry.
  Future<void> add(Uint8List? bytes) async {
    if (bytes == null) return;
    final index = state.photos.length;
    _put(state._with(photos: [...state.photos, _photo(bytes)]));
    if (index == 0) await _read(bytes);
    await _upload(index);
  }

  /// Uploads photo [index] again after a failure.
  Future<void> retry(int index) => _upload(index);

  /// Removes photo [index].
  void remove(int index) =>
      _put(state._with(photos: [...state.photos]..removeAt(index)));

  /// Sets the expiry date by hand.
  void expiry(DateTime date) {
    _picked = true;
    _put(state._with(expiresOn: date));
  }

  /// Whether [licence] can be sent: photos up, plus the number and expiry
  /// when its type asks for them.
  bool ready(Licence licence, String number) =>
      state.uploaded &&
      (!licence.asksNumber || number.trim().isNotEmpty) &&
      (!licence.asksExpiry || state.expiresOn != null);

  /// Sends [licence] with the typed [number]; details its type does not ask
  /// for stay out.
  Future<void> save(Licence licence, String number) async {
    if (!ready(licence, number)) return;
    final expires = state.expiresOn;
    _put(state._with(saving: true));
    try {
      await _repo.save(
        licence.serviceId,
        LicenceInput(
          number: licence.asksNumber ? number.trim() : null,
          expiresOn: licence.asksExpiry
              ? DateFormat('yyyy-MM-dd').format(expires!)
              : null,
          mediaIds: [for (final p in state.photos) p.mediaId!],
        ),
      );
      _put(state._with(done: true));
    } on Object catch (e) {
      _put(state._with(failure: AppFailure.from(e)));
    }
  }

  Future<void> _read(Uint8List bytes) async {
    final read = await _reader.read(bytes);
    // A renewal's new photo beats the date on file, but not one the partner
    // picked by hand.
    final date = _picked ? state.expiresOn : read.expiresOn ?? state.expiresOn;
    _put(state._with(read: read, expiresOn: date));
  }

  Future<void> _upload(int index) async {
    final bytes = state.photos[index].bytes;
    _set(index, _photo(bytes));
    try {
      _set(index, (
        bytes: bytes,
        mediaId: await _repo.upload(bytes),
        failure: null,
      ));
    } on Object catch (e) {
      _set(index, (bytes: bytes, mediaId: null, failure: AppFailure.from(e)));
    }
  }

  void _set(int index, LicencePhoto photo) {
    // The photo may have been removed while it was uploading.
    if (index >= state.photos.length) return;
    if (!identical(state.photos[index].bytes, photo.bytes)) return;
    _put(state._with(photos: [...state.photos]..[index] = photo));
  }

  // Uploads can finish after the page is gone.
  void _put(LicenceFormState value) {
    if (!isClosed) emit(value);
  }

  static LicencePhoto _photo(Uint8List bytes) =>
      (bytes: bytes, mediaId: null, failure: null);
}
