import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pao_core/src/calls/call_api.dart';
import 'package:pao_core/src/calls/call_cubit.dart';
import 'package:pao_core/src/calls/call_media.dart';
import 'package:pao_core/src/calls/call_screen.dart';

/// A route that owns one call: it starts the call when shown and hangs up
/// when left.
class CallPage extends StatefulWidget {
  /// Rings the other side of [bookingId].
  CallPage.dial({
    required CallApi api,
    required CallMedia media,
    required String bookingId,
    required this.name,
    required this.about,
    super.key,
  }) : create = (() {
         final cubit = CallCubit(api, media);
         unawaited(cubit.dial(bookingId));
         return cubit;
       });

  /// Shows the call [callId] ringing this phone (M40).
  CallPage.ringing({
    required CallApi api,
    required CallMedia media,
    required String callId,
    required this.name,
    required this.about,
    super.key,
  }) : create = (() => CallCubit(api, media, ringing: callId));

  /// Makes the call.
  final CallCubit Function() create;

  /// Who is on the other side.
  final String name;

  /// What the call is about.
  final String about;

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  late final CallCubit _cubit = widget.create();

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CallScreen(cubit: _cubit, name: widget.name, about: widget.about);
}
