//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'menu_photos_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MenuPhotosInput {
  /// Returns a new [MenuPhotosInput] instance.
  MenuPhotosInput({required this.mediaIds});

  @JsonKey(name: r'mediaIds', required: true, includeIfNull: false)
  final Set<String> mediaIds;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MenuPhotosInput &&
            runtimeType == other.runtimeType &&
            equals([mediaIds], [other.mediaIds]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([mediaIds]);

  factory MenuPhotosInput.fromJson(Map<String, dynamic> json) =>
      _$MenuPhotosInputFromJson(json);

  Map<String, dynamic> toJson() => _$MenuPhotosInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
