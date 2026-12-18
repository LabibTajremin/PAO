//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/section_reviewer.dart';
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

    required this.reviewers,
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

  /// Admins whose roles open this section but not every section, by name; empty means unassigned.
  @JsonKey(name: r'reviewers', required: true, includeIfNull: false)
  final List<SectionReviewer> reviewers;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is VerificationSection &&
            runtimeType == other.runtimeType &&
            equals(
              [itemType, pending, unclaimed, oldestSubmittedAt, reviewers],
              [
                other.itemType,
                other.pending,
                other.unclaimed,
                other.oldestSubmittedAt,
                other.reviewers,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        itemType,
        pending,
        unclaimed,
        oldestSubmittedAt,
        reviewers,
      ]);

  factory VerificationSection.fromJson(Map<String, dynamic> json) =>
      _$VerificationSectionFromJson(json);

  Map<String, dynamic> toJson() => _$VerificationSectionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
