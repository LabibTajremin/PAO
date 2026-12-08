/// A joined call: its id and what the media needs to enter its room.
class CallSession {
  /// Creates the session.
  const CallSession({
    required this.callId,
    required this.url,
    required this.token,
  });

  /// The call's id on the server.
  final String callId;

  /// The media server address.
  final String url;

  /// The access token for the call's room.
  final String token;
}

/// One call in a booking's call log.
class CallEntry {
  /// Creates the entry.
  const CallEntry({
    required this.id,
    required this.mine,
    required this.status,
    required this.startedAt,
    this.answeredAt,
    this.endedAt,
  });

  /// The call's id on the server.
  final String id;

  /// Whether this side placed the call.
  final bool mine;

  /// `ringing`, `answered`, `ended`, `missed` or `declined`.
  final String status;

  /// When it started ringing.
  final DateTime startedAt;

  /// When it was answered.
  final DateTime? answeredAt;

  /// When it ended.
  final DateTime? endedAt;

  /// How long the two talked; null when they never did.
  Duration? get talked {
    final from = answeredAt;
    final to = endedAt;
    return from == null || to == null ? null : to.difference(from);
  }
}

/// The server side of calls, which each app binds to its own endpoints
/// (customer bookings or partner jobs).
abstract interface class CallApi {
  /// Rings the other side of [bookingId].
  Future<CallSession> start(String bookingId);

  /// Answers a ringing call.
  Future<CallSession> answer(String callId);

  /// Hangs up, declines or cancels the call.
  Future<void> end(String callId);

  /// The calls of [bookingId], newest first.
  Future<List<CallEntry>> log(String bookingId);
}
