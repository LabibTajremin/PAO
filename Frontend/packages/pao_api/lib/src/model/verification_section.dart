//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/item_type.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'verification_section.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VerificationSection {
  /// Returns a new [VerificationSection] instance.
  VerificationSection({
    required this.itemType,

    required this.pending,

    required this.unclaimed,

    this.oldestSubmittedAt,
  });

  @JsonKey(name: r'itemType', required: true, includeIfNull: false)
  final ItemType itemType;

  /// Partners waiting for this section.
  @JsonKey(name: r'pending', required: true, includeIfNull: false)
  final int pending;

  /// Of those, the ones no other reviewer holds.
  @JsonKey(name: r'unclaimed', required: true, includeIfNull: false)
  final int unclaimed;

  @JsonKey(name: r'oldestSubmittedAt', required: false, includeIfNull: false)
  final DateTime? oldestSubmittedAt;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is VerificationSection &&
            runtimeType == other.runtimeType &&
            equals(
              [itemType, pending, unclaimed, oldestSubmittedAt],
              [
                other.itemType,
                other.pending,
                other.unclaimed,
                other.oldestSubmittedAt,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([itemType, pending, unclaimed, oldestSubmittedAt]);

  factory VerificationSection.fromJson(Map<String, dynamic> json) =>
      _$VerificationSectionFromJson(json);

  Map<String, dynamic> toJson() => _$VerificationSectionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
