//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'licence_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LicenceInput {
  /// Returns a new [LicenceInput] instance.
  LicenceInput({this.number, this.expiresOn, required this.mediaIds});

  /// Needed when the licence type asks for it; ignored otherwise.
  @JsonKey(name: r'number', required: false, includeIfNull: false)
  final String? number;

  /// The last day the licence is valid; needed when the type asks for it, ignored otherwise.
  @JsonKey(name: r'expiresOn', required: false, includeIfNull: false)
  final String? expiresOn;

  /// Uploaded `licence` photos.
  @JsonKey(name: r'mediaIds', required: true, includeIfNull: false)
  final List<String> mediaIds;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LicenceInput &&
            runtimeType == other.runtimeType &&
            equals(
              [number, expiresOn, mediaIds],
              [other.number, other.expiresOn, other.mediaIds],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([number, expiresOn, mediaIds]);

  factory LicenceInput.fromJson(Map<String, dynamic> json) =>
      _$LicenceInputFromJson(json);

  Map<String, dynamic> toJson() => _$LicenceInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
