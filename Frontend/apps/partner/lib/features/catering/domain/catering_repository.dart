import 'dart:typed_data';

import 'package:pao_api/pao_api.dart';

/// The partner's caterer setup and menu photos (M38, M39; ADR-0051).
abstract interface class CateringRepository {
  /// The setup; defaults until first saved.
  Future<CatererSetup> setup();

  /// Saves the setup.
  Future<CatererSetup> save(CatererSetupInput input);

  /// Every menu photo with its review status, newest first.
  Future<List<MenuPhoto>> photos();

  /// Uploads one photo and returns its media ID.
  Future<String> upload(Uint8List bytes);

  /// Sends uploaded photos for review.
  Future<List<MenuPhoto>> add(List<String> mediaIds);

  /// Removes photo [id].
  Future<List<MenuPhoto>> remove(String id);
}
