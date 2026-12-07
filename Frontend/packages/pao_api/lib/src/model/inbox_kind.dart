//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

enum InboxKind {
  @JsonValue(r'offer')
  offer(r'offer'),
  @JsonValue(r'message')
  message(r'message');

  const InboxKind(this.value);

  final String value;

  @override
  String toString() => value;
}
