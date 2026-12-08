import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pao_core/pao_core.dart';

/// A [CallApi] that records what the cubit asks.
class FakeCallApi implements CallApi {
  final List<String> calls = [];
  Exception? fail;
  List<CallEntry> entries = [];

  final String url = 'wss://calls';

  CallSession _session() => CallSession(callId: 'c1', url: url, token: 'tok');

  @override
  Future<CallSession> start(String bookingId) async {
    calls.add('start $bookingId');
    final f = fail;
    if (f != null) throw f;
    return _session();
  }

  @override
  Future<CallSession> answer(String callId) async {
    calls.add('answer $callId');
    return _session();
  }

  @override
  Future<void> end(String callId) async {
    calls.add('end $callId');
    final f = fail;
    if (f != null) throw f;
  }

  @override
  Future<List<CallEntry>> log(String bookingId) async {
    calls.add('log $bookingId');
    final f = fail;
    if (f != null) throw f;
    return entries;
  }
}

/// A [CallMedia] whose other side the test moves.
class FakeCallMedia implements CallMedia {
  final List<String> calls = [];
  final ValueNotifier<CallPeer> other = ValueNotifier(CallPeer.waiting);
  Exception? fail;

  /// Holds [join] until completed.
  Completer<void>? hold;

  @override
  ValueListenable<CallPeer> get peer => other;

  @override
  Future<void> join(String url, String token) async {
    calls.add('join $url $token');
    await hold?.future;
    final f = fail;
    if (f != null) throw f;
  }

  @override
  Future<void> mute({required bool muted}) async => calls.add('mute $muted');

  @override
  Future<void> speaker({required bool on}) async => calls.add('speaker $on');

  @override
  Future<void> leave() async {
    calls.add('leave');
    other.value = CallPeer.left;
  }
}

/// A log entry for call `c1` in [status].
CallEntry entry(String status) => CallEntry(
  id: 'c1',
  mine: true,
  status: status,
  startedAt: DateTime.utc(2026, 12, 8, 10),
);
