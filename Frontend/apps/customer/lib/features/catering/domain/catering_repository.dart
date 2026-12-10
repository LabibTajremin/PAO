import 'package:pao_api/pao_api.dart';

/// What the caterer search needs before it can list anyone (C72).
class CateringContext {
  /// Creates the context.
  const CateringContext({required this.service, required this.address});

  /// The catering service, with its catalog prices.
  final Service service;

  /// The customer's default address; null until one is saved.
  final Address? address;
}

/// Caterer search and profiles (C72, C73; ADR-0051).
abstract interface class CateringRepository {
  /// The service and the address the search runs from.
  Future<CateringContext> context(String serviceId);

  /// Caterers who reach [addressId] for [type], on [day] when given
  /// (0 is Sunday), nearest first.
  Future<List<CatererCard>> caterers({
    required String serviceId,
    required CateringType type,
    required String addressId,
    int? day,
  });

  /// One caterer with their minimums and approved menu photos.
  Future<Caterer> caterer({
    required String providerId,
    required String serviceId,
    String? addressId,
  });
}

/// Whether [service] is sold by caterers: a scheduled delivery counted in
/// meals or guests, unlike a bazar package.
bool isCatering(Service service) =>
    service.serviceModel == ServiceModel.scheduledDelivery &&
    switch (service.schedule?.unit) {
      QuantityUnit.meals || QuantityUnit.guests => true,
      _ => false,
    };

/// The tab a catering service opens on: office for meals, party for guests.
CateringType defaultType(Service service) =>
    service.schedule?.unit == QuantityUnit.guests
    ? CateringType.party
    : CateringType.office;

/// The lowest catalog price of [service], in paisa; every caterer charges
/// the catalog prices (ADR-0035), so this is the "from" price on each card.
int? fromPrice(Service service) {
  final prices = [
    for (final s in service.subServices ?? const <SubService>[])
      if (s.published) s.price,
  ];
  return prices.isEmpty ? null : prices.reduce((a, b) => a < b ? a : b);
}
