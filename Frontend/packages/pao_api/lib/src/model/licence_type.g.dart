// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'licence_type.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LicenceTypeCWProxy {
  LicenceType id(String id);

  LicenceType name(LocalizedText name);

  LicenceType active(bool active);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceType(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceType(...).copyWith(id: 12, name: "My name")
  /// ```
  LicenceType call({String id, LocalizedText name, bool active});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLicenceType.copyWith(...)` or call `instanceOfLicenceType.copyWith.fieldName(value)` for a single field.
class _$LicenceTypeCWProxyImpl implements _$LicenceTypeCWProxy {
  const _$LicenceTypeCWProxyImpl(this._value);

  final LicenceType _value;

  @override
  LicenceType id(String id) => call(id: id);

  @override
  LicenceType name(LocalizedText name) => call(name: name);

  @override
  LicenceType active(bool active) => call(active: active);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceType(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceType(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LicenceType call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? active = const $CopyWithPlaceholder(),
  }) {
    return LicenceType(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as LocalizedText,
      active: active == const $CopyWithPlaceholder() || active == null
          ? _value.active
          // ignore: cast_nullable_to_non_nullable
          : active as bool,
    );
  }
}

extension $LicenceTypeCopyWith on LicenceType {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLicenceType.copyWith(...)` or `instanceOfLicenceType.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LicenceTypeCWProxy get copyWith => _$LicenceTypeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LicenceType _$LicenceTypeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LicenceType', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name', 'active']);
      final val = LicenceType(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert(
          'name',
          (v) => LocalizedText.fromJson(v as Map<String, dynamic>),
        ),
        active: $checkedConvert('active', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$LicenceTypeToJson(LicenceType instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name.toJson(),
      'active': instance.active,
    };
