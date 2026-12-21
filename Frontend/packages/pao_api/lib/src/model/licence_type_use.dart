//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/licence_requirement.dart';
import 'package:pao_api/src/model/localized_text.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'licence_type_use.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LicenceTypeUse {
  /// Returns a new [LicenceTypeUse] instance.
  LicenceTypeUse({
    required this.serviceId,

    required this.name,

    required this.requirement,
  });

  @JsonKey(name: r'serviceId', required: true, includeIfNull: false)
  final String serviceId;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final LocalizedText name;

  @JsonKey(name: r'requirement', required: true, includeIfNull: false)
  final LicenceRequirement requirement;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LicenceTypeUse &&
            runtimeType == other.runtimeType &&
            equals(
              [serviceId, name, requirement],
              [other.serviceId, other.name, other.requirement],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([serviceId, name, requirement]);

  factory LicenceTypeUse.fromJson(Map<String, dynamic> json) =>
      _$LicenceTypeUseFromJson(json);

  Map<String, dynamic> toJson() => _$LicenceTypeUseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
