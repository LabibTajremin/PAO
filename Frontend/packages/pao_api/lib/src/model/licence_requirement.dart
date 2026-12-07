//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Whether partners of a service show a licence; off is the default.
enum LicenceRequirement {
  /// Whether partners of a service show a licence; off is the default.
  @JsonValue(r'off')
  off(r'off'),

  /// Whether partners of a service show a licence; off is the default.
  @JsonValue(r'optional')
  optional(r'optional'),

  /// Whether partners of a service show a licence; off is the default.
  @JsonValue(r'required')
  required_(r'required');

  const LicenceRequirement(this.value);

  final String value;

  @override
  String toString() => value;
}
