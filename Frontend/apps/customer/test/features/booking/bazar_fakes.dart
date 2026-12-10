import 'dart:async';
import 'dart:typed_data';

import 'package:pao_api/pao_api.dart';
import 'package:pao_customer/features/booking/domain/booking_repository.dart';

import 'booking_fixtures.dart' as fx;

/// A booking store for Bazar orders whose list photo uploads finish when the
/// test says so.
class FakeBazarRepository implements BookingRepository {
  /// Uploads in the order they started.
  final uploads = <Completer<String>>[];

  /// Bazar orders sent.
  final orders = <BazarOrderInput>[];

  @override
  Future<BookingOptions> options(String serviceId, String providerId) async =>
      BookingOptions(
        service: Service.fromJson(fx.service(model: 'shopping_list')),
        provider: ProviderPublicProfile.fromJson(fx.providerProfile),
        addresses: await addresses(),
      );

  @override
  Future<List<Address>> addresses() async => [
    Address.fromJson(fx.address('a1', isDefault: true)),
  ];

  @override
  Future<Booking> create(BookingCreate request, {required String key}) =>
      throw UnsupportedError('a Bazar order goes through createBazar');

  @override
  Future<Booking> createBazar(
    BazarOrderInput request, {
    required String key,
  }) async {
    orders.add(request);
    return Booking.fromJson(fx.booking(status: 'requested'));
  }

  @override
  Future<String> uploadListPhoto(Uint8List bytes) {
    final upload = Completer<String>();
    uploads.add(upload);
    return upload.future;
  }

  @override
  Future<Booking> booking(String id) async =>
      Booking.fromJson(fx.booking(status: 'requested'));
}
