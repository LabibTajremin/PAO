import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

import 'fakes.dart';

Widget _app(Widget home) => MaterialApp(
  theme: PaoTheme.light(),
  locale: const Locale('en'),
  supportedLocales: PaoLocales.all,
  localizationsDelegates: const [
    PaoL10n.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  home: home,
);

/// A home screen that opens [page], so closing it can be seen.
Widget _opener(Widget page) => Builder(
  builder: (context) => TextButton(
    onPressed: () =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page)),
    child: const Text('open'),
  ),
);

void main() {
  late FakeCallApi api;
  late FakeCallMedia media;

  setUp(() {
    api = FakeCallApi();
    media = FakeCallMedia();
  });

  testWidgets('dialling shows the call, its controls and the talk time, then '
      'closes after hanging up', (tester) async {
    await tester.pumpWidget(
      _app(
        _opener(
          CallPage.dial(
            api: api,
            media: media,
            bookingId: 'b1',
            name: 'Rahim Uddin',
            about: 'Booking PAO-24817',
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Rahim Uddin'), findsOneWidget);
    expect(find.text('Ringing…'), findsOneWidget);
    expect(find.text('Booking PAO-24817'), findsOneWidget);
    expect(find.text('Free in-app call. Your number stays private.'), findsOne);
    await tester.tap(find.bySemanticsLabel('Mute'));
    await tester.tap(find.bySemanticsLabel('Speaker'));
    await tester.pump();
    expect(media.calls, containsAll(['mute true', 'speaker true']));
    expect(find.byIcon(Icons.mic_off), findsOneWidget);
    media.other.value = CallPeer.present;
    await tester.pump();
    expect(find.text('00:00'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('End'));
    await tester.pump();
    expect(find.text('Call ended'), findsOneWidget);
    expect(find.bySemanticsLabel('End'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('a ringing call answers or declines (M40)', (tester) async {
    await tester.pumpWidget(
      _app(
        CallPage.ringing(
          api: api,
          media: media,
          callId: 'c9',
          name: 'Sadia Akter',
          about: 'Job PAO-24817',
        ),
      ),
    );
    expect(find.text('Incoming PAO call'), findsOneWidget);
    expect(find.text('Connecting…'), findsOneWidget);
    expect(find.bySemanticsLabel('Decline'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Answer'));
    await tester.pump();
    expect(api.calls, ['answer c9']);
    expect(find.text('Incoming PAO call'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the last line says how the call ended', (tester) async {
    for (final (setup, text) in <(void Function(), String)>[
      (
        () => api.fail = Exception('409'),
        "Couldn't connect the call. Check your internet.",
      ),
      (() => api.entries = [entry('declined')], 'Call not answered'),
    ]) {
      api = FakeCallApi();
      media = FakeCallMedia();
      setup();
      final cubit = CallCubit(
        api,
        media,
        pollEvery: const Duration(seconds: 1),
      );
      await tester.pumpWidget(
        _app(
          CallScreen(
            cubit: cubit,
            name: 'Rahim',
            about: 'b',
            closeAfter: Duration.zero,
          ),
        ),
      );
      await cubit.dial('b1');
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text(text), findsOneWidget);
      await cubit.close();
      await tester.pumpAndSettle();
    }
    api = FakeCallApi();
    media = FakeCallMedia();
    final quiet = CallCubit(
      api,
      media,
      ringFor: const Duration(seconds: 1),
      pollEvery: const Duration(minutes: 1),
    );
    await tester.pumpWidget(
      _app(CallScreen(cubit: quiet, name: 'R', about: 'b')),
    );
    await quiet.dial('b1');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('No answer'), findsOneWidget);
    await quiet.close();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('the call button notes that numbers stay private', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: CallButton(name: 'Rahim', onPressed: () => taps++),
        ),
      ),
    );
    await tester.tap(find.text('Call Rahim, free'));
    expect(taps, 1);
    expect(find.text('Free in-app call. Your number stays private.'), findsOne);
  });

  testWidgets('the call log shows who called, when and the outcome', (
    tester,
  ) async {
    final at = DateTime.utc(2026, 12, 8, 10);
    CallEntry call(String status, {bool mine = true, bool talked = false}) =>
        CallEntry(
          id: status,
          mine: mine,
          status: status,
          startedAt: at,
          answeredAt: talked ? at : null,
          endedAt: talked ? at.add(const Duration(seconds: 134)) : null,
        );
    await tester.pumpWidget(_app(const Scaffold(body: CallLog(calls: []))));
    expect(find.text('Calls'), findsNothing);
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: CallLog(
            calls: [
              call('ended', talked: true),
              call('missed', mine: false),
              call('declined'),
              call('ringing'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Calls'), findsOneWidget);
    expect(find.text('2 min 14 s'), findsOneWidget);
    expect(find.text('Missed'), findsOneWidget);
    expect(find.text('Not answered'), findsOneWidget);
    expect(find.textContaining('They called'), findsOneWidget);
    expect(find.textContaining('You called'), findsNWidgets(3));
  });

  testWidgets('the loader shows the log, or nothing when it fails', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Column(
            children: [
              CallLogLoader(load: () async => [entry('missed')]),
              CallLogLoader(load: () async => throw Exception('offline')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Missed'), findsOneWidget);
  });

  testWidgets('talk time ticks every second', (tester) async {
    var now = DateTime.utc(2026, 12, 8, 10, 1, 5);
    await tester.pumpWidget(
      _app(CallElapsed(since: DateTime.utc(2026, 12, 8, 10), now: () => now)),
    );
    expect(find.text('01:05'), findsOneWidget);
    now = now.add(const Duration(seconds: 61));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('02:06'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
