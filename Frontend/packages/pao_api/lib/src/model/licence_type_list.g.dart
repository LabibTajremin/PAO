// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'licence_type_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LicenceTypeListCWProxy {
  LicenceTypeList items(List<LicenceType> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceTypeList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceTypeList(...).copyWith(id: 12, name: "My name")
  /// ```
  LicenceTypeList call({List<LicenceType> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLicenceTypeList.copyWith(...)` or call `instanceOfLicenceTypeList.copyWith.fieldName(value)` for a single field.
class _$LicenceTypeListCWProxyImpl implements _$LicenceTypeListCWProxy {
  const _$LicenceTypeListCWProxyImpl(this._value);

  final LicenceTypeList _value;

  @override
  LicenceTypeList items(List<LicenceType> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceTypeList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceTypeList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LicenceTypeList call({Object? items = const $CopyWithPlaceholder()}) {
    return LicenceTypeList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<LicenceType>,
    );
  }
}

extension $LicenceTypeListCopyWith on LicenceTypeList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLicenceTypeList.copyWith(...)` or `instanceOfLicenceTypeList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LicenceTypeListCWProxy get copyWith => _$LicenceTypeListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LicenceTypeList _$LicenceTypeListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LicenceTypeList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = LicenceTypeList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => LicenceType.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LicenceTypeListToJson(LicenceTypeList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
