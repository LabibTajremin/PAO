import 'package:flutter/widgets.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_partner/features/licences/domain/licence_repository.dart';
import 'package:pao_partner/l10n/generated/partner_localizations.dart';
import 'package:pao_partner/shared/formats.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The badge text of [licence]; an expired licence says so whatever its review.
String licenceStatusLabel(PartnerL10n t, Licence licence) => licence.expired
    ? t.licStatusExpired
    : switch (licence.status) {
        LicenceStatus.missing => t.licStatusMissing,
        LicenceStatus.pending => t.licStatusPending,
        LicenceStatus.approved => t.licStatusApproved,
        LicenceStatus.rejected => t.licStatusRejected,
      };

/// The badge tone of [licence].
PaoTone licenceStatusTone(Licence licence) => licence.expired
    ? PaoTone.danger
    : switch (licence.status) {
        LicenceStatus.missing => PaoTone.neutral,
        LicenceStatus.pending => PaoTone.warning,
        LicenceStatus.approved => PaoTone.success,
        LicenceStatus.rejected => PaoTone.danger,
      };

/// What [licence] is for, then its expiry and any rejection reason.
List<String> licenceLines(BuildContext context, Licence licence, DateTime now) {
  final t = context.t;
  final service = context.local(licence.serviceName);
  final on = licence.expiresOn;
  final expiry = on == null
      ? null
      : licence.expired
      ? t.licExpiredOn(context.day(on))
      : DateTime.parse(on).difference(now) < licenceWarning
      ? t.licExpiresOn(context.day(on))
      : t.profValidUntil(context.day(on));
  return [
    if (licence.requirement == LicenceRequirement.required_)
      t.licRequired(service)
    else
      t.licOptional(service),
    ?expiry,
    ?licence.rejectionReason,
  ];
}
