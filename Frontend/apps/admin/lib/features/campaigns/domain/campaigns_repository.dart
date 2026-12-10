import 'package:pao_api/pao_api.dart';

/// Offers and messages to customers (A16; ADR-0049).
abstract interface class CampaignsRepository {
  /// The newest campaigns, scheduled and sent.
  Future<List<Campaign>> list();

  /// Schedules [input]; the worker sends it within a minute of its time.
  Future<Campaign> create(CampaignInput input);

  /// Every service, for the "booked this service" rule.
  Future<List<Service>> services();

  /// The first customer whose name or phone matches [query], if any.
  Future<AdminCustomerSummary?> findCustomer(String query);
}
