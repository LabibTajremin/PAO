// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_photo_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MenuPhotoListCWProxy {
  MenuPhotoList items(List<MenuPhoto> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MenuPhotoList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MenuPhotoList(...).copyWith(id: 12, name: "My name")
  /// ```
  MenuPhotoList call({List<MenuPhoto> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMenuPhotoList.copyWith(...)` or call `instanceOfMenuPhotoList.copyWith.fieldName(value)` for a single field.
class _$MenuPhotoListCWProxyImpl implements _$MenuPhotoListCWProxy {
  const _$MenuPhotoListCWProxyImpl(this._value);

  final MenuPhotoList _value;

  @override
  MenuPhotoList items(List<MenuPhoto> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MenuPhotoList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MenuPhotoList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MenuPhotoList call({Object? items = const $CopyWithPlaceholder()}) {
    return MenuPhotoList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<MenuPhoto>,
    );
  }
}

extension $MenuPhotoListCopyWith on MenuPhotoList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMenuPhotoList.copyWith(...)` or `instanceOfMenuPhotoList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MenuPhotoListCWProxy get copyWith => _$MenuPhotoListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MenuPhotoList _$MenuPhotoListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MenuPhotoList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = MenuPhotoList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => MenuPhoto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MenuPhotoListToJson(MenuPhotoList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
