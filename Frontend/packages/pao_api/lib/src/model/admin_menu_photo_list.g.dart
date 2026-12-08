// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_menu_photo_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminMenuPhotoListCWProxy {
  AdminMenuPhotoList items(List<AdminMenuPhoto> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminMenuPhotoList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminMenuPhotoList(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminMenuPhotoList call({List<AdminMenuPhoto> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminMenuPhotoList.copyWith(...)` or call `instanceOfAdminMenuPhotoList.copyWith.fieldName(value)` for a single field.
class _$AdminMenuPhotoListCWProxyImpl implements _$AdminMenuPhotoListCWProxy {
  const _$AdminMenuPhotoListCWProxyImpl(this._value);

  final AdminMenuPhotoList _value;

  @override
  AdminMenuPhotoList items(List<AdminMenuPhoto> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminMenuPhotoList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminMenuPhotoList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminMenuPhotoList call({Object? items = const $CopyWithPlaceholder()}) {
    return AdminMenuPhotoList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<AdminMenuPhoto>,
    );
  }
}

extension $AdminMenuPhotoListCopyWith on AdminMenuPhotoList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminMenuPhotoList.copyWith(...)` or `instanceOfAdminMenuPhotoList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminMenuPhotoListCWProxy get copyWith =>
      _$AdminMenuPhotoListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminMenuPhotoList _$AdminMenuPhotoListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminMenuPhotoList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = AdminMenuPhotoList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => AdminMenuPhoto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminMenuPhotoListToJson(AdminMenuPhotoList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
