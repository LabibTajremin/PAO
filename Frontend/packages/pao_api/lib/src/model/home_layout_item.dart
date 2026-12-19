//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/home_badge.dart';
import 'package:pao_api/src/model/localized_text.dart';
import 'package:pao_api/src/model/home_tile_size.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'home_layout_item.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HomeLayoutItem {
  /// Returns a new [HomeLayoutItem] instance.
  HomeLayoutItem({
    required this.key,

    required this.visible,

    this.badge,

    this.title,

    this.subtitle,

    this.size,
  });

  /// A service id (customer) or a partner screen: earnings, jobs, documents, schedule, ratings, training, help.
  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @JsonKey(name: r'visible', required: true, includeIfNull: false)
  final bool visible;

  @JsonKey(name: r'badge', required: false, includeIfNull: false)
  final HomeBadge? badge;

  /// The admin's title, 1–40 characters; absent keeps what the app derives.
  @JsonKey(name: r'title', required: false, includeIfNull: false)
  final LocalizedText? title;

  /// The admin's line under the title, 1–60 characters; absent keeps what the app derives.
  @JsonKey(name: r'subtitle', required: false, includeIfNull: false)
  final LocalizedText? subtitle;

  /// The card size the admin pinned; absent sizes the tile by its place.
  @JsonKey(name: r'size', required: false, includeIfNull: false)
  final HomeTileSize? size;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HomeLayoutItem &&
            runtimeType == other.runtimeType &&
            equals(
              [key, visible, badge, title, subtitle, size],
              [
                other.key,
                other.visible,
                other.badge,
                other.title,
                other.subtitle,
                other.size,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([key, visible, badge, title, subtitle, size]);

  factory HomeLayoutItem.fromJson(Map<String, dynamic> json) =>
      _$HomeLayoutItemFromJson(json);

  Map<String, dynamic> toJson() => _$HomeLayoutItemToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
