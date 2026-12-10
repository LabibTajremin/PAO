// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_layout_item.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HomeLayoutItemCWProxy {
  HomeLayoutItem key(String key);

  HomeLayoutItem visible(bool visible);

  HomeLayoutItem badge(HomeBadge? badge);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HomeLayoutItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HomeLayoutItem(...).copyWith(id: 12, name: "My name")
  /// ```
  HomeLayoutItem call({String key, bool visible, HomeBadge? badge});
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

HomeLayoutItem _$HomeLayoutItemFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HomeLayoutItem', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['key', 'visible']);
      final val = HomeLayoutItem(
        key: $checkedConvert('key', (v) => v as String),
        visible: $checkedConvert('visible', (v) => v as bool),
        badge: $checkedConvert(
          'badge',
          (v) =>
              v == null ? null : HomeBadge.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$HomeLayoutItemToJson(HomeLayoutItem instance) =>
    <String, dynamic>{
      'key': instance.key,
      'visible': instance.visible,
      'badge': ?instance.badge?.toJson(),
    };
