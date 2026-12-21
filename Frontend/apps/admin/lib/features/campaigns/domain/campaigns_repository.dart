import 'package:pao_api/pao_api.dart';

/// Offers and messages to customers (A16; ADR-0049).
abstract interface class CampaignsRepository {
  /// The newest campaigns: drafts, scheduled and sent.
  Future<List<Campaign>> list();

  /// Schedules [input], or keeps it as a draft; the worker sends it within a
  /// minute of its time.
  Future<Campaign> create(CampaignInput input);

  /// Rewrites the draft or waiting campaign [id].
  Future<Campaign> update(String id, CampaignInput input);

  /// Deletes the draft or waiting campaign [id].
  Future<void> delete(String id);

  /// How many customers [input] reaches now and what the first would read.
  Future<CampaignPreview> preview(CampaignInput input);

  /// Every service, for the "booked this service" rule.
  Future<List<Service>> services();

  /// The first customer whose name or phone matches [query], if any.
  Future<AdminCustomerSummary?> findCustomer(String query);
}
