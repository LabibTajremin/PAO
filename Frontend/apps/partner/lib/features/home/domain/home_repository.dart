import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';

/// What the dashboard shows (M15).
class HomeSummary {
  /// Creates the summary.
  const HomeSummary({
    required this.earnedToday,
    required this.jobsToday,
    required this.requests,
    this.active,
    this.tiles = const [],
  });

  /// Today's earnings in paisa (Asia/Dhaka day).
  final int earnedToday;

  /// Jobs completed today.
  final int jobsToday;

  /// The job in hand, if any.
  final BookingSummary? active;

  /// Requests waiting for an answer.
  final List<BookingSummary> requests;

  /// The home tiles the admin arranged (M15, ADR-0046); empty when they
  /// could not be read, so the seeded order shows.
  final List<HomeTile> tiles;
}

/// The seeded tiles, shown when the layout cannot be read.
final List<HomeTile> defaultTiles = [
  HomeTile(key: 'earnings', size: HomeTileSizeEnum.large),
  HomeTile(key: 'jobs', size: HomeTileSizeEnum.large),
  HomeTile(key: 'documents', size: HomeTileSizeEnum.medium),
  HomeTile(key: 'schedule', size: HomeTileSizeEnum.medium),
  HomeTile(key: 'ratings', size: HomeTileSizeEnum.small),
  HomeTile(key: 'training', size: HomeTileSizeEnum.small),
  HomeTile(key: 'help', size: HomeTileSizeEnum.small),
];

/// Presence and the dashboard (P-04).
abstract interface class HomeRepository {
  /// Today's earnings, the active job and open requests.
  Future<HomeSummary> summary();

  /// Goes online at [at]; returns how often to send heartbeats.
  Future<Duration> goOnline(GeoPoint at);

  /// Goes offline; the server stops storing the location.
  Future<void> goOffline();

  /// Reports the position while online.
  Future<void> heartbeat(GeoPoint at);
}

const List<BookingStatus> _progress = [
  BookingStatus.inProgress,
  BookingStatus.arrived,
  BookingStatus.onTheWay,
  BookingStatus.accepted,
];

/// The job furthest along among [jobs], which is the one the provider is on.
BookingSummary? activeJob(List<BookingSummary> jobs) {
  for (final status in _progress) {
    final job = jobs.where((j) => j.status == status).firstOrNull;
    if (job != null) return job;
  }
  return null;
}
