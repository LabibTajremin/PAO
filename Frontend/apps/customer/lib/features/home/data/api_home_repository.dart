import 'package:dio/dio.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/home/domain/home_repository.dart';
import 'package:pao_customer/features/location/data/api_address_repository.dart';
import 'package:pao_customer/features/location/domain/address_repository.dart';

/// [CatalogRepository] on the PAO API.
class ApiCatalogRepository implements CatalogRepository {
  /// Creates the repository.
  ApiCatalogRepository(Dio api) : _api = CustomerApi(api);

  final CustomerApi _api;

  @override
  Future<List<Category>> categories() async =>
      publishedOf((await _api.getCatalog()).data!);
}

/// [HomeRepository] on the PAO API.
class ApiHomeRepository implements HomeRepository {
  /// Creates the repository.
  ApiHomeRepository(Dio api)
    : _addresses = ApiAddressRepository(api),
      _catalog = ApiCatalogRepository(api),
      _bookings = CustomerBookingsApi(api),
      _customer = CustomerApi(api);

  final AddressRepository _addresses;
  final CatalogRepository _catalog;
  final CustomerBookingsApi _bookings;
  final CustomerApi _customer;

  @override
  Future<HomeData> load() async {
    final parts = await Future.wait<Object?>([
      _addresses.list(),
      _catalog.categories(),
      _quietly(_active),
      _quietly(_banners),
      _quietly(_tiles),
    ]);
    final addresses = parts[0]! as List<Address>;
    final current = defaultOf(addresses);
    return HomeData(
      addresses: addresses,
      categories: parts[1]! as List<Category>,
      active: parts[2] as BookingSummary?,
      banners: parts[3] as List<Banner>? ?? const [],
      tiles: parts[4] as List<HomeTile>? ?? const [],
      coverage: current == null
          ? null
          : await _quietly(
              () => _addresses.coverage(
                GeoPoint(current.location.lat, current.location.lng),
              ),
            ),
    );
  }

  @override
  Future<void> makeDefault(String addressId) =>
      _addresses.makeDefault(addressId);

  Future<BookingSummary?> _active() async => activeOf(
    (await _bookings.listCustomerBookings(tab: 'upcoming')).data!.items,
  );

  Future<List<Banner>> _banners() async =>
      (await _customer.getBanners()).data!.banners;

  Future<List<HomeTile>> _tiles() async =>
      (await _customer.getCustomerHomeLayout()).data!.tiles;

  /// Banners, tiles, the active booking and the area check only add to
  /// home: when they fail the customer still sees the catalog.
  Future<T?> _quietly<T>(Future<T?> Function() read) async {
    try {
      return await read();
    } on Object {
      return null;
    }
  }
}
