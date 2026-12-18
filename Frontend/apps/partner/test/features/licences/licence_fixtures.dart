import 'dart:async';
import 'dart:typed_data';

import 'package:pao_api/pao_api.dart';
import 'package:pao_partner/features/licences/domain/licence_repository.dart';

import '../jobs/fixtures.dart';

/// The service the licences are for.
const licenceServiceId = '77777777-7777-7777-7777-777777777777';

/// One licence as `GET /v1/provider/licences` returns it.
Map<String, Object?> licenceJson({
  String serviceId = licenceServiceId,
  String service = 'Driver',
  String name = 'Driving licence',
  String requirement = 'required',
  String status = 'approved',
  bool expired = false,
  String? number = 'DK0123456L00001',
  String? expiresOn = '2028-01-14',
  String? reason,
  bool asksNumber = true,
  bool asksExpiry = true,
}) => {
  'serviceId': serviceId,
  'serviceName': named(service),
  'requirement': requirement,
  'licenceName': named(name),
  'asksNumber': asksNumber,
  'asksExpiry': asksExpiry,
  'status': status,
  'expired': expired,
  'number': ?number,
  'expiresOn': ?expiresOn,
  'mediaIds': <String>[],
  'rejectionReason': ?reason,
};

/// [licenceJson] as the API model.
Licence licence({
  bool expired = false,
  String? expiresOn = '2028-01-14',
  String status = 'approved',
  String? number = 'DK0123456L00001',
  bool asksNumber = true,
  bool asksExpiry = true,
}) => Licence.fromJson(
  licenceJson(
    expired: expired,
    expiresOn: expiresOn,
    status: status,
    number: number,
    asksNumber: asksNumber,
    asksExpiry: asksExpiry,
  ),
);

/// A licence store whose uploads finish when the test says so.
class FakeLicenceRepository implements LicenceRepository {
  /// Creates the store holding [licences].
  FakeLicenceRepository([List<Licence>? licences])
    : licences = licences ?? [licence(status: 'missing', number: null)];

  /// What [list] returns.
  final List<Licence> licences;

  /// Uploads in the order they started.
  final uploads = <Completer<String>>[];

  /// Licences sent.
  final saved = <(String, LicenceInput)>[];

  /// Thrown by the next [save].
  Exception? saveError;

  @override
  Future<List<Licence>> list() async => licences;

  @override
  Future<String> upload(Uint8List bytes) {
    final upload = Completer<String>();
    uploads.add(upload);
    return upload.future;
  }

  @override
  Future<void> save(String serviceId, LicenceInput input) async {
    final error = saveError;
    saveError = null;
    if (error != null) throw error;
    saved.add((serviceId, input));
  }
}
