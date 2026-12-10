/// Where a call is.
enum CallPhase {
  /// Asking the server and joining the room.
  connecting,

  /// Ringing the other side.
  ringing,

  /// The other side is ringing this phone (M40).
  incoming,

  /// Both are talking.
  active,

  /// Over; [CallState.end] says how.
  ended,
}

/// How a call ended, for the last line on the call screen.
enum CallEnd {
  /// Someone hung up after talking, or this side cancelled.
  hungUp,

  /// Nobody answered in time.
  unanswered,

  /// The other side declined or cancelled.
  declined,

  /// The call could not be placed or joined.
  failed,
}

/// A call as the call screen shows it (C74, M40).
class CallState {
  /// Creates the state.
  const CallState({
    required this.phase,
    this.callId,
    this.muted = false,
    this.speaker = false,
    this.since,
    this.end,
  });

  /// Where the call is.
  final CallPhase phase;

  /// The server's id, once known.
  final String? callId;

  /// Whether the microphone is off.
  final bool muted;

  /// Whether the loudspeaker is on.
  final bool speaker;

  /// When the two started talking.
  final DateTime? since;

  /// How the call ended, once [phase] is [CallPhase.ended].
  final CallEnd? end;

  /// A copy with the given fields changed.
  CallState copyWith({
    CallPhase? phase,
    String? callId,
    bool? muted,
    bool? speaker,
    DateTime? since,
    CallEnd? end,
  }) => CallState(
    phase: phase ?? this.phase,
    callId: callId ?? this.callId,
    muted: muted ?? this.muted,
    speaker: speaker ?? this.speaker,
    since: since ?? this.since,
    end: end ?? this.end,
  );
}
