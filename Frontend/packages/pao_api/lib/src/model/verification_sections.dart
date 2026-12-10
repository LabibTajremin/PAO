//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/verification_section.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'verification_sections.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class VerificationSections {
  /// Returns a new [VerificationSections] instance.
  VerificationSections({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<VerificationSection> items;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is VerificationSections &&
            runtimeType == other.runtimeType &&
            equals([items], [other.items]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([items]);

  factory VerificationSections.fromJson(Map<String, dynamic> json) =>
      _$VerificationSectionsFromJson(json);

  Map<String, dynamic> toJson() => _$VerificationSectionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
