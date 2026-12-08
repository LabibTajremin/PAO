import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_core/src/calls/call_api.dart';
import 'package:pao_core/src/calls/call_media.dart';
import 'package:pao_core/src/calls/call_state.dart';

/// Places, answers and ends one in-app call (P34, ADR-0053).
class CallCubit extends Cubit<CallState> {
  /// Creates the cubit for a call this side places with [dial], or, given
  /// [ringing], for that call ringing this phone.
  CallCubit(
    this._api,
    this._media, {
    String? ringing,
    DateTime Function()? now,
    this.ringFor = const Duration(seconds: 45),
    this.pollEvery = const Duration(seconds: 3),
  }) : _now = now ?? DateTime.now,
       super(
         ringing == null
             ? const CallState(phase: CallPhase.connecting)
             : CallState(phase: CallPhase.incoming, callId: ringing),
       ) {
    _media.peer.addListener(_onPeer);
  }

  final CallApi _api;
  final CallMedia _media;
  final DateTime Function() _now;

  /// How long an unanswered call rings before it counts as missed.
  final Duration ringFor;

  /// How often a ringing call checks whether the other side declined.
  final Duration pollEvery;

  Timer? _giveUp;
  Timer? _poll;
  String? _bookingId;

  /// Rings the other side of [bookingId].
  Future<void> dial(String bookingId) async {
    _bookingId = bookingId;
    await _join(() => _api.start(bookingId), CallPhase.ringing);
    if (state.phase != CallPhase.ringing) return;
    _giveUp = Timer(ringFor, () => unawaited(_finish(CallEnd.unanswered)));
    _poll = Timer.periodic(pollEvery, (_) => unawaited(_check()));
  }

  /// Answers the ringing call.
  Future<void> answer() async {
    final id = state.callId;
    if (state.phase != CallPhase.incoming || id == null) return;
    emit(state.copyWith(phase: CallPhase.connecting));
    await _join(() => _api.answer(id), CallPhase.connecting);
  }

  /// Hangs up, cancels or declines.
  Future<void> hangUp() => _finish(CallEnd.hungUp);

  /// Turns the microphone off or back on.
  Future<void> toggleMute() async {
    final muted = !state.muted;
    emit(state.copyWith(muted: muted));
    await _media.mute(muted: muted);
  }

  /// Switches between loudspeaker and earpiece.
  Future<void> toggleSpeaker() async {
    final on = !state.speaker;
    emit(state.copyWith(speaker: on));
    await _media.speaker(on: on);
  }

  Future<void> _join(
    Future<CallSession> Function() session,
    CallPhase next,
  ) async {
    try {
      final s = await session();
      // Hung up while the server was answering: the call it made must end too.
      if (state.phase == CallPhase.ended) {
        await _api.end(s.callId).catchError((Object _) {});
        return;
      }
      emit(state.copyWith(callId: s.callId, phase: next));
      await _media.join(s.url, s.token);
      if (state.phase == CallPhase.ended) {
        await _media.leave();
        return;
      }
      _onPeer();
    } on Object {
      await _finish(CallEnd.failed);
    }
  }

  void _onPeer() {
    if (isClosed || state.phase == CallPhase.ended) return;
    switch (_media.peer.value) {
      case CallPeer.present when state.phase != CallPhase.active:
        _stopRinging();
        emit(state.copyWith(phase: CallPhase.active, since: _now()));
      case CallPeer.left:
        unawaited(_finish(CallEnd.hungUp));
      case _:
    }
  }

  // The callee's decline only reaches the caller through the server.
  Future<void> _check() async {
    final id = state.callId;
    final booking = _bookingId;
    if (id == null || booking == null) return;
    final log = await _api.log(booking).catchError((Object _) => <CallEntry>[]);
    final gone = log.any((c) => c.id == id && c.status != 'ringing');
    if (gone && state.phase == CallPhase.ringing) {
      await _finish(CallEnd.declined, tell: false);
    }
  }

  Future<void> _finish(CallEnd how, {bool tell = true}) async {
    if (isClosed || state.phase == CallPhase.ended) return;
    _stopRinging();
    final id = state.callId;
    emit(state.copyWith(phase: CallPhase.ended, end: how));
    // Both sides may hang up at once; the second end is refused and harmless.
    if (tell && id != null) await _api.end(id).catchError((Object _) {});
    await _media.leave();
  }

  void _stopRinging() {
    _giveUp?.cancel();
    _poll?.cancel();
  }

  @override
  Future<void> close() async {
    _stopRinging();
    _media.peer.removeListener(_onPeer);
    await _finish(CallEnd.hungUp);
    await super.close();
  }
}
