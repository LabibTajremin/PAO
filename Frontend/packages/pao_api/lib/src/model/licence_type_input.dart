//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/localized_text.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'licence_type_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LicenceTypeInput {
  /// Returns a new [LicenceTypeInput] instance.
  LicenceTypeInput({
    required this.name,

    this.active,

    this.issuedBy,

    this.asksNumber,

    this.asksExpiry,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final LocalizedText name;

  /// Whether services may ask for it; true when absent.
  @JsonKey(name: r'active', required: false, includeIfNull: false)
  final bool? active;

  /// Who issues it, e.g. BRTA; 1-80 characters in each language.
  @JsonKey(name: r'issuedBy', required: false, includeIfNull: false)
  final LocalizedText? issuedBy;

  /// Whether partners type its number; true when absent.
  @JsonKey(name: r'asksNumber', required: false, includeIfNull: false)
  final bool? asksNumber;

  /// Whether partners type its last valid day; true when absent.
  @JsonKey(name: r'asksExpiry', required: false, includeIfNull: false)
  final bool? asksExpiry;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LicenceTypeInput &&
            runtimeType == other.runtimeType &&
            equals(
              [name, active, issuedBy, asksNumber, asksExpiry],
              [
                other.name,
                other.active,
                other.issuedBy,
                other.asksNumber,
                other.asksExpiry,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([name, active, issuedBy, asksNumber, asksExpiry]);

  factory LicenceTypeInput.fromJson(Map<String, dynamic> json) =>
      _$LicenceTypeInputFromJson(json);

  Map<String, dynamic> toJson() => _$LicenceTypeInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
