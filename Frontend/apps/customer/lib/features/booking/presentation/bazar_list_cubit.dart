import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_customer/features/booking/domain/booking_repository.dart';

/// The Bazar list being written (C71): items, budget and an optional photo.
class BazarListState {
  /// Creates the state.
  const BazarListState({
    this.items = const [],
    this.budgetTaka,
    this.photo,
    this.photoId,
    this.photoFailed = false,
  });

  /// What to buy, in the order written.
  final List<ShoppingItem> items;

  /// The most the shopper may spend, in taka; null until typed.
  final int? budgetTaka;

  /// The handwritten list photo, shown while it uploads and after.
  final Uint8List? photo;

  /// The uploaded photo's media ID.
  final String? photoId;

  /// The photo upload failed; it can be tried again.
  final bool photoFailed;

  /// The budget is typed but outside what the API takes.
  bool get badBudget {
    final b = budgetTaka;
    return b != null &&
        (b < BazarListCubit.minBudget || b > BazarListCubit.maxBudget);
  }

  /// The list as the API takes it; null while it cannot be sent yet.
  ShoppingListInput? get input {
    final b = budgetTaka;
    final uploading = photo != null && photoId == null;
    if (items.isEmpty || b == null || badBudget || uploading) return null;
    return ShoppingListInput(
      items: items,
      budgetPaisa: b * 100,
      listMediaId: photoId,
    );
  }
}

/// Edits the Bazar list and uploads its photo as soon as it is taken.
class BazarListCubit extends Cubit<BazarListState> {
  /// Creates an empty list.
  BazarListCubit(this._repo) : super(const BazarListState());

  final BookingRepository _repo;

  /// Most items one list may hold (API limit).
  static const maxItems = 40;

  /// Smallest budget, in taka.
  static const minBudget = 100;

  /// Largest budget, in taka.
  static const maxBudget = 50000;

  /// Adds an item; returns false when it was not added.
  bool add(String name, String quantity) {
    final n = name.trim();
    final q = quantity.trim().isEmpty ? '1' : quantity.trim();
    if (n.isEmpty || state.items.length >= maxItems) return false;
    _emit(
      items: [
        ...state.items,
        ShoppingItem(name: n, quantity: q),
      ],
    );
    return true;
  }

  /// Removes the item at [index].
  void remove(int index) => _emit(items: [...state.items]..removeAt(index));

  /// Sets the budget from the typed [text].
  void budget(String text) => emit(
    BazarListState(
      items: state.items,
      budgetTaka: int.tryParse(text.trim()),
      photo: state.photo,
      photoId: state.photoId,
      photoFailed: state.photoFailed,
    ),
  );

  /// Attaches [bytes] as the list photo; a cancelled pick passes null.
  Future<void> photo(Uint8List? bytes) async {
    if (bytes == null) return;
    _photo(bytes, null, failed: false);
    try {
      final id = await _repo.uploadListPhoto(bytes);
      // A newer photo or a removal while this one uploaded wins.
      if (!isClosed && state.photo == bytes) _photo(bytes, id, failed: false);
    } on Object {
      if (!isClosed && state.photo == bytes) _photo(bytes, null, failed: true);
    }
  }

  /// Uploads the failed photo again.
  Future<void> retryPhoto() => photo(state.photo);

  /// Drops the list photo.
  void removePhoto() => _photo(null, null, failed: false);

  void _photo(Uint8List? bytes, String? id, {required bool failed}) => emit(
    BazarListState(
      items: state.items,
      budgetTaka: state.budgetTaka,
      photo: bytes,
      photoId: id,
      photoFailed: failed,
    ),
  );

  void _emit({required List<ShoppingItem> items}) => emit(
    BazarListState(
      items: items,
      budgetTaka: state.budgetTaka,
      photo: state.photo,
      photoId: state.photoId,
      photoFailed: state.photoFailed,
    ),
  );
}
