//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Used for women-only services and to choose illustrations (C05).
enum CustomerGender {
  /// Used for women-only services and to choose illustrations (C05).
  @JsonValue(r'male')
  male(r'male'),

  /// Used for women-only services and to choose illustrations (C05).
  @JsonValue(r'female')
  female(r'female');

  const CustomerGender(this.value);

  final String value;

  @override
  String toString() => value;
}
