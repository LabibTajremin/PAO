// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_tile.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HomeTileCWProxy {
  HomeTile key(String key);

  HomeTile size(HomeTileSizeEnum size);

  HomeTile badge(HomeBadge? badge);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HomeTile(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HomeTile(...).copyWith(id: 12, name: "My name")
  /// ```
  HomeTile call({String key, HomeTileSizeEnum size, HomeBadge? badge});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfHomeTile.copyWith(...)` or call `instanceOfHomeTile.copyWith.fieldName(value)` for a single field.
class _$HomeTileCWProxyImpl implements _$HomeTileCWProxy {
  const _$HomeTileCWProxyImpl(this._value);

  final HomeTile _value;

  @override
  HomeTile key(String key) => call(key: key);

  @override
  HomeTile size(HomeTileSizeEnum size) => call(size: size);

  @override
  HomeTile badge(HomeBadge? badge) => call(badge: badge);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HomeTile(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HomeTile(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  HomeTile call({
    Object? key = const $CopyWithPlaceholder(),
    Object? size = const $CopyWithPlaceholder(),
    Object? badge = const $CopyWithPlaceholder(),
  }) {
    return HomeTile(
      key: key == const $CopyWithPlaceholder() || key == null
          ? _value.key
          // ignore: cast_nullable_to_non_nullable
          : key as String,
      size: size == const $CopyWithPlaceholder() || size == null
          ? _value.size
          // ignore: cast_nullable_to_non_nullable
          : size as HomeTileSizeEnum,
      badge: badge == const $CopyWithPlaceholder()
          ? _value.badge
          // ignore: cast_nullable_to_non_nullable
          : badge as HomeBadge?,
    );
  }
}

extension $HomeTileCopyWith on HomeTile {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfHomeTile.copyWith(...)` or `instanceOfHomeTile.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HomeTileCWProxy get copyWith => _$HomeTileCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeTile _$HomeTileFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HomeTile', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['key', 'size']);
      final val = HomeTile(
        key: $checkedConvert('key', (v) => v as String),
        size: $checkedConvert(
          'size',
          (v) => $enumDecode(_$HomeTileSizeEnumEnumMap, v),
        ),
        badge: $checkedConvert(
          'badge',
          (v) =>
              v == null ? null : HomeBadge.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$HomeTileToJson(HomeTile instance) => <String, dynamic>{
  'key': instance.key,
  'size': _$HomeTileSizeEnumEnumMap[instance.size]!,
  'badge': ?instance.badge?.toJson(),
};

const _$HomeTileSizeEnumEnumMap = {
  HomeTileSizeEnum.large: 'large',
  HomeTileSizeEnum.medium: 'medium',
  HomeTileSizeEnum.small: 'small',
};
