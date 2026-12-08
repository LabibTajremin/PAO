import 'dart:async';
import 'dart:typed_data';

import 'package:pao_api/pao_api.dart';
import 'package:pao_partner/features/bazar/domain/shopping_repository.dart';
import 'package:pao_partner/features/catering/domain/catering_repository.dart';

/// A menu photo in [status].
MenuPhoto menuPhoto(String id, MenuPhotoStatus status, {String? reason}) =>
    MenuPhoto(
      id: id,
      status: status,
      url: 'http://s3.test/$id.jpg',
      rejectionReason: reason,
      createdAt: DateTime.utc(2026, 12, 8),
    );

/// An in-memory [CateringRepository]; uploads wait for the test.
class FakeCateringRepository implements CateringRepository {
  /// Uploads in the order they started.
  final uploads = <Completer<String>>[];

  /// Photos held.
  final photoList = <MenuPhoto>[];

  /// Thrown by the next call that reads or changes photos.
  Exception? error;

  @override
  Future<CatererSetup> setup() async => throw error ?? Exception('offline');

  @override
  Future<CatererSetup> save(CatererSetupInput input) =>
      throw UnimplementedError();

  @override
  Future<List<MenuPhoto>> photos() async => _check([...photoList]);

  @override
  Future<String> upload(Uint8List bytes) {
    final c = Completer<String>();
    uploads.add(c);
    return c.future;
  }

  @override
  Future<List<MenuPhoto>> add(List<String> mediaIds) async {
    photoList.addAll([
      for (final id in mediaIds) menuPhoto(id, MenuPhotoStatus.pending),
    ]);
    return _check([...photoList]);
  }

  @override
  Future<List<MenuPhoto>> remove(String id) async {
    photoList.removeWhere((p) => p.id == id);
    return _check([...photoList]);
  }

  List<MenuPhoto> _check(List<MenuPhoto> list) {
    final e = error;
    error = null;
    if (e != null) throw e;
    return list;
  }
}

/// An in-memory [ShoppingRepository]; uploads wait for the test.
class FakeShoppingRepository implements ShoppingRepository {
  /// Uploads in the order they started.
  final uploads = <Completer<String>>[];

  /// Receipts sent.
  final receipts = <ShoppingReceiptInput>[];

  /// Thrown by the next [receipt].
  Exception? receiptError;

  @override
  Future<ShoppingList> list(String bookingId) async => ShoppingList(
    bookingId: bookingId,
    items: [ShoppingItem(name: 'Rice', quantity: '5 kg')],
    budgetPaisa: 200000,
    receiptPhotoUrls: const [],
  );

  @override
  Future<String> upload(Uint8List bytes) {
    final c = Completer<String>();
    uploads.add(c);
    return c.future;
  }

  @override
  Future<ShoppingList> receipt(
    String bookingId,
    ShoppingReceiptInput input,
  ) async {
    final e = receiptError;
    receiptError = null;
    if (e != null) throw e;
    receipts.add(input);
    return await list(bookingId);
  }
}
