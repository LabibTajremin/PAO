//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/inbox_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'inbox_message.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InboxMessage {
  /// Returns a new [InboxMessage] instance.
  InboxMessage({
    required this.id,

    required this.kind,

    required this.title,

    required this.body,

    this.code,

    this.discountPercent,

    this.discountCapPaisa,

    this.expiresAt,

    required this.read,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final InboxKind kind;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final String body;

  /// The customer's own single-use code; offers only.
  @JsonKey(name: r'code', required: false, includeIfNull: false)
  final String? code;

  // minimum: 1
  // maximum: 90
  @JsonKey(name: r'discountPercent', required: false, includeIfNull: false)
  final int? discountPercent;

  /// The most the offer takes off.
  @JsonKey(name: r'discountCapPaisa', required: false, includeIfNull: false)
  final int? discountCapPaisa;

  @JsonKey(name: r'expiresAt', required: false, includeIfNull: false)
  final DateTime? expiresAt;

  @JsonKey(name: r'read', required: true, includeIfNull: false)
  final bool read;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is InboxMessage &&
            runtimeType == other.runtimeType &&
            equals(
              [
                id,
                kind,
                title,
                body,
                code,
                discountPercent,
                discountCapPaisa,
                expiresAt,
                read,
                createdAt,
              ],
              [
                other.id,
                other.kind,
                other.title,
                other.body,
                other.code,
                other.discountPercent,
                other.discountCapPaisa,
                other.expiresAt,
                other.read,
                other.createdAt,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        id,
        kind,
        title,
        body,
        code,
        discountPercent,
        discountCapPaisa,
        expiresAt,
        read,
        createdAt,
      ]);

  factory InboxMessage.fromJson(Map<String, dynamic> json) =>
      _$InboxMessageFromJson(json);

  Map<String, dynamic> toJson() => _$InboxMessageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
