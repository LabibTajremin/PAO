//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/home_badge.dart';
import 'package:pao_api/src/model/localized_text.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'home_tile.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HomeTile {
  /// Returns a new [HomeTile] instance.
  HomeTile({
    required this.key,

    required this.size,

    this.badge,

    this.title,

    this.subtitle,
  });

  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  /// The admin's pinned size, else by place: 1–2 large, 3–4 medium, 5–7 small.
  @JsonKey(name: r'size', required: true, includeIfNull: false)
  final HomeTileSizeEnum size;

  @JsonKey(name: r'badge', required: false, includeIfNull: false)
  final HomeBadge? badge;

  /// The admin's title, 1–40 characters; absent keeps what the app derives.
  @JsonKey(name: r'title', required: false, includeIfNull: false)
  final LocalizedText? title;

  /// The admin's line under the title, 1–60 characters; absent keeps what the app derives.
  @JsonKey(name: r'subtitle', required: false, includeIfNull: false)
  final LocalizedText? subtitle;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HomeTile &&
            runtimeType == other.runtimeType &&
            equals(
              [key, size, badge, title, subtitle],
              [other.key, other.size, other.badge, other.title, other.subtitle],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([key, size, badge, title, subtitle]);

  factory HomeTile.fromJson(Map<String, dynamic> json) =>
      _$HomeTileFromJson(json);

  Map<String, dynamic> toJson() => _$HomeTileToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// The admin's pinned size, else by place: 1–2 large, 3–4 medium, 5–7 small.
enum HomeTileSizeEnum {
  /// The admin's pinned size, else by place: 1–2 large, 3–4 medium, 5–7 small.
  @JsonValue(r'large')
  large(r'large'),

  /// The admin's pinned size, else by place: 1–2 large, 3–4 medium, 5–7 small.
  @JsonValue(r'medium')
  medium(r'medium'),

  /// The admin's pinned size, else by place: 1–2 large, 3–4 medium, 5–7 small.
  @JsonValue(r'small')
  small(r'small');

  const HomeTileSizeEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
