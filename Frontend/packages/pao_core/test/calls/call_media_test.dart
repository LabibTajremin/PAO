import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:mocktail/mocktail.dart';
import 'package:pao_core/pao_core.dart';

class _Room extends Mock implements lk.Room;

class _Me extends Mock implements lk.LocalParticipant;

class _Them extends Mock implements lk.RemoteParticipant;

void main() {
  late _Room room;
  late _Me me;
  late VoidCallback changed;
  var others = <String, lk.RemoteParticipant>{};
  var state = lk.ConnectionState.connected;
  final speaker = <bool>[];

  setUp(() {
    room = _Room();
    me = _Me();
    others = {};
    state = lk.ConnectionState.connected;
    speaker.clear();
    when(
      () => room.addListener(any()),
    ).thenAnswer((i) => changed = i.positionalArguments.first as VoidCallback);
    when(() => room.connect(any(), any())).thenAnswer((_) async {});
    when(() => room.localParticipant).thenReturn(me);
    when(() => room.remoteParticipants)
        .thenAnswer((_) => UnmodifiableMapView(others));
    when(() => room.connectionState).thenAnswer((_) => state);
    when(() => room.disconnect()).thenAnswer((_) async {});
    when(() => room.dispose()).thenAnswer((_) async => true);
    when(() => me.setMicrophoneEnabled(any())).thenAnswer((_) async => null);
  });

  LiveKitCallMedia media() =>
      LiveKitCallMedia(() => room, ({required on}) async => speaker.add(on));

  test('joins with the microphone on and follows the other side', () async {
    final m = media();
    await m.join('wss://calls', 'tok');
    verify(() => room.connect('wss://calls', 'tok')).called(1);
    verify(() => me.setMicrophoneEnabled(true)).called(1);
    expect(m.peer.value, CallPeer.waiting);
    others = {'them': _Them()};
    changed();
    expect(m.peer.value, CallPeer.present);
    others = {};
    changed();
    expect(m.peer.value, CallPeer.left);
    others = {'them': _Them()};
    changed();
    expect(m.peer.value, CallPeer.left, reason: 'a call does not restart');
  });

  test('a dropped connection ends the call before anyone joined', () async {
    final m = media();
    await m.join('wss://calls', 'tok');
    state = lk.ConnectionState.disconnected;
    changed();
    expect(m.peer.value, CallPeer.left);
  });

  test('mute and speaker reach the room and the switch', () async {
    final m = media();
    await m.mute(muted: true);
    await m.join('wss://calls', 'tok');
    await m.mute(muted: true);
    verify(() => me.setMicrophoneEnabled(false)).called(1);
    await m.speaker(on: true);
    expect(speaker, [true]);
  });

  test('leave disconnects once and marks the call over', () async {
    final m = media();
    await m.leave();
    verifyNever(() => room.disconnect());
    await m.join('wss://calls', 'tok');
    await m.leave();
    await m.leave();
    verify(() => room.disconnect()).called(1);
    verify(() => room.dispose()).called(1);
    expect(m.peer.value, CallPeer.left);
  });
}
