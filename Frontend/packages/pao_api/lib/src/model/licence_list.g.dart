// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'licence_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LicenceListCWProxy {
  LicenceList items(List<Licence> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceList(...).copyWith(id: 12, name: "My name")
  /// ```
  LicenceList call({List<Licence> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLicenceList.copyWith(...)` or call `instanceOfLicenceList.copyWith.fieldName(value)` for a single field.
class _$LicenceListCWProxyImpl implements _$LicenceListCWProxy {
  const _$LicenceListCWProxyImpl(this._value);

  final LicenceList _value;

  @override
  LicenceList items(List<Licence> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LicenceList call({Object? items = const $CopyWithPlaceholder()}) {
    return LicenceList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Licence>,
    );
  }
}

extension $LicenceListCopyWith on LicenceList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLicenceList.copyWith(...)` or `instanceOfLicenceList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LicenceListCWProxy get copyWith => _$LicenceListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LicenceList _$LicenceListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LicenceList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = LicenceList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Licence.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LicenceListToJson(LicenceList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
