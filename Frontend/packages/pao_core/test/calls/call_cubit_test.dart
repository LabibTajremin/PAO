import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pao_core/pao_core.dart';

import 'fakes.dart';

Future<void> _wait([int ms = 0]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  late FakeCallApi api;
  late FakeCallMedia media;
  final at = DateTime.utc(2026, 12, 8, 10);

  setUp(() {
    api = FakeCallApi();
    media = FakeCallMedia();
  });

  CallCubit cubit({String? ringing, int ringMs = 1000}) => CallCubit(
    api,
    media,
    ringing: ringing,
    now: () => at,
    ringFor: Duration(milliseconds: ringMs),
    pollEvery: const Duration(milliseconds: 5),
  );

  test('dialling rings, turns active when the other side joins and hangs up '
      'when they leave', () async {
    final c = cubit();
    expect(c.state.phase, CallPhase.connecting);
    await c.dial('b1');
    expect((c.state.phase, c.state.callId), (CallPhase.ringing, 'c1'));
    expect(media.calls, ['join wss://calls tok']);
    media.other.value = CallPeer.present;
    expect((c.state.phase, c.state.since), (CallPhase.active, at));
    media.other.value = CallPeer.present;
    await c.toggleMute();
    await c.toggleSpeaker();
    expect((c.state.muted, c.state.speaker), (true, true));
    media.other.value = CallPeer.left;
    await _wait();
    expect((c.state.phase, c.state.end), (CallPhase.ended, CallEnd.hungUp));
    expect(api.calls, contains('end c1'));
    expect(media.calls, [
      'join wss://calls tok',
      'mute true',
      'speaker true',
      'leave',
    ]);
    await c.close();
  });

  test('nobody answering ends the call as unanswered', () async {
    final c = cubit(ringMs: 30);
    await c.dial('b1');
    await _wait(60);
    expect(c.state.end, CallEnd.unanswered);
    expect(api.calls.where((x) => x == 'end c1'), hasLength(1));
    await c.close();
  });

  test('a decline seen on the server ends the ringing without telling it '
      'again, and a failing check keeps ringing', () async {
    final c = cubit();
    await c.dial('b1');
    api.entries = [entry('ringing')];
    await _wait(12);
    expect(c.state.phase, CallPhase.ringing);
    api.fail = Exception('offline');
    await _wait(12);
    expect(c.state.phase, CallPhase.ringing);
    api
      ..fail = null
      ..entries = [entry('declined')];
    await _wait(12);
    expect(c.state.end, CallEnd.declined);
    expect(api.calls, isNot(contains('end c1')));
    await c.close();
  });

  test('a failed start or join ends the call as failed', () async {
    api.fail = Exception('409');
    final c = cubit();
    await c.dial('b1');
    expect(c.state.end, CallEnd.failed);
    await c.close();
    api.fail = null;
    media.fail = Exception('no media');
    final d = cubit();
    await d.dial('b1');
    expect((d.state.end, api.calls.last), (CallEnd.failed, 'end c1'));
    await d.close();
  });

  test('an incoming call answers, joins and turns active with the caller '
      'already there', () async {
    final c = cubit(ringing: 'c9');
    expect((c.state.phase, c.state.callId), (CallPhase.incoming, 'c9'));
    media.other.value = CallPeer.waiting;
    await c.answer();
    expect(api.calls, ['answer c9']);
    expect(c.state.phase, CallPhase.connecting);
    media.other.value = CallPeer.present;
    expect(c.state.phase, CallPhase.active);
    await c.answer();
    expect(api.calls, ['answer c9'], reason: 'answering twice is ignored');
    await c.close();
  });

  test(
    'declining an incoming call ends it once; closing early is safe',
    () async {
      final c = cubit(ringing: 'c9');
      await c.hangUp();
      await c.hangUp();
      expect(api.calls, ['end c9']);
      final early = cubit();
      final dialling = early.dial('b1');
      await early.close();
      await dialling;
      expect(early.state.phase, CallPhase.ended);
    },
  );

  test('a check without a booking or call id does nothing', () async {
    final c = cubit(ringing: 'c9');
    await _wait(12);
    expect(api.calls, isEmpty);
    await c.close();
  });

  test('hanging up while joining leaves the room once joined, and a call '
      'the server made after hanging up is ended', () async {
    final c = cubit(ringing: 'c9');
    media.hold = Completer();
    final answering = c.answer();
    await _wait();
    expect(media.calls, ['join wss://calls tok']);
    await c.hangUp();
    media.hold!.complete();
    await answering;
    expect(media.calls.where((x) => x == 'leave'), hasLength(2));
    await c.close();
    final early = cubit();
    final dialling = early.dial('b1');
    await early.close();
    await dialling;
    expect(early.state.phase, CallPhase.ended);
    expect(api.calls.last, 'end c1');
  });
}
