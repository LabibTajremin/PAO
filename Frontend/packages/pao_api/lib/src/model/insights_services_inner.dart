//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/localized_text.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'insights_services_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InsightsServicesInner {
  /// Returns a new [InsightsServicesInner] instance.
  InsightsServicesInner({
    required this.serviceId,

    required this.name,

    required this.providers,

    required this.today,

    required this.missed,
  });

  @JsonKey(name: r'serviceId', required: true, includeIfNull: false)
  final String serviceId;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final LocalizedText name;

  /// Verified, active partners offering it.
  @JsonKey(name: r'providers', required: true, includeIfNull: false)
  final int providers;

  @JsonKey(name: r'today', required: true, includeIfNull: false)
  final int today;

  @JsonKey(name: r'missed', required: true, includeIfNull: false)
  final int missed;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is InsightsServicesInner &&
            runtimeType == other.runtimeType &&
            equals(
              [serviceId, name, providers, today, missed],
              [
                other.serviceId,
                other.name,
                other.providers,
                other.today,
                other.missed,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([serviceId, name, providers, today, missed]);

  factory InsightsServicesInner.fromJson(Map<String, dynamic> json) =>
      _$InsightsServicesInnerFromJson(json);

  Map<String, dynamic> toJson() => _$InsightsServicesInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
