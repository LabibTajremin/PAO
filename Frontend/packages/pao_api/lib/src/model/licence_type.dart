//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/licence_type_use.dart';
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
  LicenceType({
    required this.id,

    required this.name,

    required this.active,

    this.issuedBy,

    required this.asksNumber,

    required this.asksExpiry,

    required this.usedBy,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final LocalizedText name;

  @JsonKey(name: r'active', required: true, includeIfNull: false)
  final bool active;

  /// Absent when unknown.
  @JsonKey(name: r'issuedBy', required: false, includeIfNull: false)
  final LocalizedText? issuedBy;

  @JsonKey(name: r'asksNumber', required: true, includeIfNull: false)
  final bool asksNumber;

  @JsonKey(name: r'asksExpiry', required: true, includeIfNull: false)
  final bool asksExpiry;

  /// Services that ask for it, by English name.
  @JsonKey(name: r'usedBy', required: true, includeIfNull: false)
  final List<LicenceTypeUse> usedBy;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LicenceType &&
            runtimeType == other.runtimeType &&
            equals(
              [id, name, active, issuedBy, asksNumber, asksExpiry, usedBy],
              [
                other.id,
                other.name,
                other.active,
                other.issuedBy,
                other.asksNumber,
                other.asksExpiry,
                other.usedBy,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        id,
        name,
        active,
        issuedBy,
        asksNumber,
        asksExpiry,
        usedBy,
      ]);

  factory LicenceType.fromJson(Map<String, dynamic> json) =>
      _$LicenceTypeFromJson(json);

  Map<String, dynamic> toJson() => _$LicenceTypeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
