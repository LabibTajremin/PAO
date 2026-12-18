// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_layout_item.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HomeLayoutItemCWProxy {
  HomeLayoutItem key(String key);

  HomeLayoutItem visible(bool visible);

  HomeLayoutItem badge(HomeBadge? badge);

  HomeLayoutItem title(LocalizedText? title);

  HomeLayoutItem subtitle(LocalizedText? subtitle);

  HomeLayoutItem size(HomeTileSize? size);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HomeLayoutItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HomeLayoutItem(...).copyWith(id: 12, name: "My name")
  /// ```
  HomeLayoutItem call({
    String key,
    bool visible,
    HomeBadge? badge,
    LocalizedText? title,
    LocalizedText? subtitle,
    HomeTileSize? size,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfHomeLayoutItem.copyWith(...)` or call `instanceOfHomeLayoutItem.copyWith.fieldName(value)` for a single field.
class _$HomeLayoutItemCWProxyImpl implements _$HomeLayoutItemCWProxy {
  const _$HomeLayoutItemCWProxyImpl(this._value);

  final HomeLayoutItem _value;

  @override
  HomeLayoutItem key(String key) => call(key: key);

  @override
  HomeLayoutItem visible(bool visible) => call(visible: visible);

  @override
  HomeLayoutItem badge(HomeBadge? badge) => call(badge: badge);

  @override
  HomeLayoutItem title(LocalizedText? title) => call(title: title);

  @override
  HomeLayoutItem subtitle(LocalizedText? subtitle) => call(subtitle: subtitle);

  @override
  HomeLayoutItem size(HomeTileSize? size) => call(size: size);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HomeLayoutItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HomeLayoutItem(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  HomeLayoutItem call({
    Object? key = const $CopyWithPlaceholder(),
    Object? visible = const $CopyWithPlaceholder(),
    Object? badge = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? subtitle = const $CopyWithPlaceholder(),
    Object? size = const $CopyWithPlaceholder(),
  }) {
    return HomeLayoutItem(
      key: key == const $CopyWithPlaceholder() || key == null
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as String,
      visible: visible == const $CopyWithPlaceholder() || visible == null
          ? _value.visible
          // ignore: cast_nullable_to_non_nullable
          : visible as bool,
      badge: badge == const $CopyWithPlaceholder()
          ? _value.badge
          // ignore: cast_nullable_to_non_nullable
          : badge as HomeBadge?,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as LocalizedText?,
      subtitle: subtitle == const $CopyWithPlaceholder()
          ? _value.subtitle
          // ignore: cast_nullable_to_non_nullable
          : subtitle as LocalizedText?,
      size: size == const $CopyWithPlaceholder()
          ? _value.size
          // ignore: cast_nullable_to_non_nullable
          : size as HomeTileSize?,
    );
  }
}

extension $HomeLayoutItemCopyWith on HomeLayoutItem {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfHomeLayoutItem.copyWith(...)` or `instanceOfHomeLayoutItem.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HomeLayoutItemCWProxy get copyWith => _$HomeLayoutItemCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeLayoutItem _$HomeLayoutItemFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('HomeLayoutItem', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['key', 'visible']);
  final val = HomeLayoutItem(
    key: $checkedConvert('key', (v) => v as String),
    visible: $checkedConvert('visible', (v) => v as bool),
    badge: $checkedConvert(
      'badge',
      (v) => v == null ? null : HomeBadge.fromJson(v as Map<String, dynamic>),
    ),
    title: $checkedConvert(
      'title',
      (v) =>
          v == null ? null : LocalizedText.fromJson(v as Map<String, dynamic>),
    ),
    subtitle: $checkedConvert(
      'subtitle',
      (v) =>
          v == null ? null : LocalizedText.fromJson(v as Map<String, dynamic>),
    ),
    size: $checkedConvert(
      'size',
      (v) => $enumDecodeNullable(_$HomeTileSizeEnumMap, v),
    ),
  );
  return val;
});

Map<String, dynamic> _$HomeLayoutItemToJson(HomeLayoutItem instance) =>
    <String, dynamic>{
      'key': instance.key,
      'visible': instance.visible,
      'badge': ?instance.badge?.toJson(),
      'title': ?instance.title?.toJson(),
      'subtitle': ?instance.subtitle?.toJson(),
      'size': ?_$HomeTileSizeEnumMap[instance.size],
    };

const _$HomeTileSizeEnumMap = {
  HomeTileSize.large: 'large',
  HomeTileSize.medium: 'medium',
  HomeTileSize.small: 'small',
};
