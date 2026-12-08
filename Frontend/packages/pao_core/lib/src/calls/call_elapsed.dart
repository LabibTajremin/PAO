import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pao_core/src/calls/call_controls.dart';

/// Talk time as mm:ss, ticking every second.
class CallElapsed extends StatefulWidget {
  /// Creates the timer from [since].
  const CallElapsed({required this.since, this.now = DateTime.now, super.key});

  /// When the two started talking.
  final DateTime since;

  /// Current time; injectable for tests.
  final DateTime Function() now;

  @override
  State<CallElapsed> createState() => _CallElapsedState();
}

class _CallElapsedState extends State<CallElapsed> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.now().difference(widget.since);
    String two(int n) => n.toString().padLeft(2, '0');
    return Text(
      '${two(d.inMinutes)}:${two(d.inSeconds % 60)}',
      style: const TextStyle(color: callText, fontSize: 16),
    );
  }
}
