import 'package:flutter/material.dart';
import 'package:pao_api/pao_api.dart' as pao;
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/app/services.dart';

/// Opens the call screen ringing the customer of [job] (C74).
void callCustomer(BuildContext context, AppServices services, pao.Booking job) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CallPage.dial(
        api: services.calls,
        media: services.callMedia(),
        bookingId: job.id,
        name: job.customer?.name ?? '',
        about: job.number,
      ),
    ),
  );
}
