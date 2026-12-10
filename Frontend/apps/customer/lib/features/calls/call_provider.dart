import 'package:flutter/material.dart';
import 'package:pao_api/pao_api.dart' as pao;
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/app/services.dart';

/// Opens the call screen ringing the provider of [booking] (C74).
void callProvider(
  BuildContext context,
  AppServices services,
  pao.Booking booking,
) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CallPage.dial(
        api: services.calls,
        media: services.callMedia(),
        bookingId: booking.id,
        name: booking.provider?.name ?? '',
        about: booking.number,
      ),
    ),
  );
}
