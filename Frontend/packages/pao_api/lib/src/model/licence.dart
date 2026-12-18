//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/licence_requirement.dart';
import 'package:pao_api/src/model/licence_status.dart';
import 'package:pao_api/src/model/localized_text.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'licence.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Licence {
  /// Returns a new [Licence] instance.
  Licence({
    required this.serviceId,

    required this.serviceName,

    required this.requirement,

    required this.licenceName,

    required this.asksNumber,

    required this.asksExpiry,

    required this.status,

    required this.expired,

    this.number,

    this.expiresOn,

    required this.mediaIds,

    this.rejectionReason,
  });

  @JsonKey(name: r'serviceId', required: true, includeIfNull: false)
  final String serviceId;

  @JsonKey(name: r'serviceName', required: true, includeIfNull: false)
  final LocalizedText serviceName;

  @JsonKey(name: r'requirement', required: true, includeIfNull: false)
  final LicenceRequirement requirement;

  @JsonKey(name: r'licenceName', required: true, includeIfNull: false)
  final LocalizedText licenceName;

  /// Whether the partner types the number.
  @JsonKey(name: r'asksNumber', required: true, includeIfNull: false)
  final bool asksNumber;

  /// Whether the partner types the last valid day; without one the licence never expires.
  @JsonKey(name: r'asksExpiry', required: true, includeIfNull: false)
  final bool asksExpiry;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final LicenceStatus status;

  /// The date passed, or a required licence is missing.
  @JsonKey(name: r'expired', required: true, includeIfNull: false)
  final bool expired;

  @JsonKey(name: r'number', required: false, includeIfNull: false)
  final String? number;

  @JsonKey(name: r'expiresOn', required: false, includeIfNull: false)
  final String? expiresOn;

  /// Admins open them with getDocumentViewUrl.
  @JsonKey(name: r'mediaIds', required: true, includeIfNull: false)
  final List<String> mediaIds;

  @JsonKey(name: r'rejectionReason', required: false, includeIfNull: false)
  final String? rejectionReason;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Licence &&
            runtimeType == other.runtimeType &&
            equals(
              [
                serviceId,
                serviceName,
                requirement,
                licenceName,
                asksNumber,
                asksExpiry,
                status,
                expired,
                number,
                expiresOn,
                mediaIds,
                rejectionReason,
              ],
              [
                other.serviceId,
                other.serviceName,
                other.requirement,
                other.licenceName,
                other.asksNumber,
                other.asksExpiry,
                other.status,
                other.expired,
                other.number,
                other.expiresOn,
                other.mediaIds,
                other.rejectionReason,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        serviceId,
        serviceName,
        requirement,
        licenceName,
        asksNumber,
        asksExpiry,
        status,
        expired,
        number,
        expiresOn,
        mediaIds,
        rejectionReason,
      ]);

  factory Licence.fromJson(Map<String, dynamic> json) =>
      _$LicenceFromJson(json);

  Map<String, dynamic> toJson() => _$LicenceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
