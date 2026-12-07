// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_layout.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HomeLayoutCWProxy {
  HomeLayout tiles(List<HomeTile> tiles);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HomeLayout(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HomeLayout(...).copyWith(id: 12, name: "My name")
  /// ```
  HomeLayout call({List<HomeTile> tiles});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfHomeLayout.copyWith(...)` or call `instanceOfHomeLayout.copyWith.fieldName(value)` for a single field.
class _$HomeLayoutCWProxyImpl implements _$HomeLayoutCWProxy {
  const _$HomeLayoutCWProxyImpl(this._value);

  final HomeLayout _value;

  @override
  HomeLayout tiles(List<HomeTile> tiles) => call(tiles: tiles);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HomeLayout(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HomeLayout(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  HomeLayout call({Object? tiles = const $CopyWithPlaceholder()}) {
    return HomeLayout(
      tiles: tiles == const $CopyWithPlaceholder() || tiles == null
          ? _value.tiles
          // ignore: cast_nullable_to_non_nullable
          : tiles as List<HomeTile>,
    );
  }
}

extension $HomeLayoutCopyWith on HomeLayout {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfHomeLayout.copyWith(...)` or `instanceOfHomeLayout.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HomeLayoutCWProxy get copyWith => _$HomeLayoutCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeLayout _$HomeLayoutFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HomeLayout', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['tiles']);
      final val = HomeLayout(
        tiles: $checkedConvert(
          'tiles',
          (v) => (v as List<dynamic>)
              .map((e) => HomeTile.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$HomeLayoutToJson(HomeLayout instance) =>
    <String, dynamic>{'tiles': instance.tiles.map((e) => e.toJson()).toList()};
