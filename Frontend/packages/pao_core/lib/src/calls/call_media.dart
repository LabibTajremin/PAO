import 'package:flutter/foundation.dart';
import 'package:livekit_client/livekit_client.dart' as lk;

/// Where the other side of a call is.
enum CallPeer {
  /// Not in the room yet: the call is still ringing.
  waiting,

  /// In the room, so both can talk.
  present,

  /// Gone, or the connection dropped: the call is over.
  left,
}

/// The audio of a call, kept apart from its state so the state is testable
/// without a media server.
abstract interface class CallMedia {
  /// Joins the call's room with the microphone on.
  Future<void> join(String url, String token);

  /// Turns the microphone off or back on.
  Future<void> mute({required bool muted});

  /// Plays the call through the loudspeaker or the earpiece.
  Future<void> speaker({required bool on});

  /// The other side, updated as they join and leave.
  ValueListenable<CallPeer> get peer;

  /// Leaves the room; safe to call more than once.
  Future<void> leave();
}

/// [CallMedia] on a LiveKit room (ADR-0053). The room and the speaker switch
/// are passed in so `main` binds the plugins and tests bind fakes.
class LiveKitCallMedia implements CallMedia {
  /// Creates the media from a room factory and the speaker switch.
  LiveKitCallMedia(this._newRoom, this._speaker);

  final lk.Room Function() _newRoom;
  final Future<void> Function({required bool on}) _speaker;
  final ValueNotifier<CallPeer> _peer = ValueNotifier(CallPeer.waiting);
  lk.Room? _room;

  @override
  ValueListenable<CallPeer> get peer => _peer;

  @override
  Future<void> join(String url, String token) async {
    final room = _newRoom();
    _room = room;
    room.addListener(() => _follow(room));
    await room.connect(url, token);
    await room.localParticipant?.setMicrophoneEnabled(true);
    _follow(room);
  }

  // A peer seen once and then gone means the call ended on their side.
  void _follow(lk.Room room) {
    final here = room.remoteParticipants.isNotEmpty;
    final dropped = room.connectionState == lk.ConnectionState.disconnected;
    if (_peer.value == CallPeer.left) return;
    if (here && !dropped) {
      _peer.value = CallPeer.present;
    } else if (_peer.value == CallPeer.present || dropped) {
      _peer.value = CallPeer.left;
    }
  }

  @override
  Future<void> mute({required bool muted}) async {
    await _room?.localParticipant?.setMicrophoneEnabled(!muted);
  }

  @override
  Future<void> speaker({required bool on}) => _speaker(on: on);

  @override
  Future<void> leave() async {
    final room = _room;
    _room = null;
    if (room == null) return;
    // Leaving first stops the listener from reading the drop as the peer's.
    _peer.value = CallPeer.left;
    await room.disconnect();
    await room.dispose();
  }
}
