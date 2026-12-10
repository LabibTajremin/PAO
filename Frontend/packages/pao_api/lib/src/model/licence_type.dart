//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/localized_text.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'licence_type.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LicenceType {
  /// Returns a new [LicenceType] instance.
  LicenceType({required this.id, required this.name, required this.active});

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final LocalizedText name;

  @JsonKey(name: r'active', required: true, includeIfNull: false)
  final bool active;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LicenceType &&
            runtimeType == other.runtimeType &&
            equals([id, name, active], [other.id, other.name, other.active]);
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([id, name, active]);

  factory LicenceType.fromJson(Map<String, dynamic> json) =>
      _$LicenceTypeFromJson(json);

  Map<String, dynamic> toJson() => _$LicenceTypeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
