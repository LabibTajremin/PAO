//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'section_reviewer.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SectionReviewer {
  /// Returns a new [SectionReviewer] instance.
  SectionReviewer({required this.id, required this.name});

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  /// The admin's name, or email when unnamed.
  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SectionReviewer &&
            runtimeType == other.runtimeType &&
            equals([id, name], [other.id, other.name]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([id, name]);

  factory SectionReviewer.fromJson(Map<String, dynamic> json) =>
      _$SectionReviewerFromJson(json);

  Map<String, dynamic> toJson() => _$SectionReviewerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
