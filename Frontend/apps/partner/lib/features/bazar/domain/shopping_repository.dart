import 'dart:typed_data';

import 'package:pao_api/pao_api.dart';

/// The Bazar list of a job and the shopper's receipt (ADR-0051).
abstract interface class ShoppingRepository {
  /// The customer's list for job [bookingId].
  Future<ShoppingList> list(String bookingId);

  /// Uploads one receipt photo and returns its media ID.
  Future<String> upload(Uint8List bytes);

  /// Records the receipt of job [bookingId].
  Future<ShoppingList> receipt(String bookingId, ShoppingReceiptInput input);
}
