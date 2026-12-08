import 'dart:typed_data';

import 'package:pao_api/pao_api.dart';

/// The partner's licences, one per service that asks for one (M31, M09b).
abstract interface class LicenceRepository {
  /// Every licence a chosen service asks for, with its review state.
  Future<List<Licence>> list();

  /// Uploads one licence photo and returns its media ID.
  Future<String> upload(Uint8List bytes);

  /// Adds or renews the licence for [serviceId]; it goes back to review.
  Future<void> save(String serviceId, LicenceInput input);
}

/// Licences closer to expiry than this get a home banner (M15c), matching the
/// first renewal reminder (P31 task 4).
const licenceWarning = Duration(days: 30);

/// The last day [licence] is valid, if it has one.
DateTime? expiryOf(Licence licence) {
  final on = licence.expiresOn;
  return on == null ? null : DateTime.parse(on);
}

/// The licence the home banner is about: an expired one first, otherwise the
/// one expiring soonest within [licenceWarning]; null when none needs action.
Licence? urgentLicence(List<Licence> all, DateTime now) {
  Licence? soonest;
  for (final licence in all) {
    if (licence.expired) return licence;
    final at = expiryOf(licence);
    if (at == null || at.difference(now) > licenceWarning) continue;
    if (soonest == null || at.isBefore(expiryOf(soonest)!)) soonest = licence;
  }
  return soonest;
}
