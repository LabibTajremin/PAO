import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pao_core/src/calls/call_api.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// A booking's calls: who called, when, and how long they talked (P34).
class CallLog extends StatelessWidget {
  /// Creates the log; nothing shows while [calls] is empty.
  const CallLog({required this.calls, super.key});

  /// The calls, newest first.
  final List<CallEntry> calls;

  @override
  Widget build(BuildContext context) {
    if (calls.isEmpty) return const SizedBox.shrink();
    final t = PaoL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.callLogTitle, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: PaoSpace.sm),
        for (final c in calls) _Row(call: c),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.call});

  final CallEntry call;

  @override
  Widget build(BuildContext context) {
    final t = PaoL10n.of(context);
    final talked = call.talked;
    final missed = talked == null && call.status != 'ringing';
    final outcome = talked != null
        ? t.callLogDuration(talked.inMinutes, talked.inSeconds % 60)
        : call.status == 'missed'
        ? t.callLogMissed
        : call.status == 'declined'
        ? t.callLogDeclined
        : '';
    final color = missed ? PaoColors.danger : context.pao.inkMuted;
    final time = DateFormat.jm(Localizations.localeOf(context).languageCode)
        .format(call.startedAt.toLocal());
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        call.mine ? Icons.call_made : Icons.call_received,
        color: color,
      ),
      title: Text('${call.mine ? t.callLogMine : t.callLogTheirs} · $time'),
      trailing: Text(outcome, style: TextStyle(color: color)),
    );
  }
}

/// Loads a booking's calls once and shows them; a failed load shows nothing,
/// since the log is extra to the booking.
class CallLogLoader extends StatefulWidget {
  /// Creates the loader.
  const CallLogLoader({required this.load, super.key});

  /// Reads the calls.
  final Future<List<CallEntry>> Function() load;

  @override
  State<CallLogLoader> createState() => _CallLogLoaderState();
}

class _CallLogLoaderState extends State<CallLogLoader> {
  late final Future<List<CallEntry>> _calls = widget.load().catchError(
    (Object _) => <CallEntry>[],
  );

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _calls,
    builder: (context, snap) => CallLog(calls: snap.data ?? const []),
  );
}
