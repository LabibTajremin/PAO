// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'licence_type_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LicenceTypeInputCWProxy {
  LicenceTypeInput name(LocalizedText name);

  LicenceTypeInput active(bool? active);

  LicenceTypeInput issuedBy(LocalizedText? issuedBy);

  LicenceTypeInput asksNumber(bool? asksNumber);

  LicenceTypeInput asksExpiry(bool? asksExpiry);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceTypeInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceTypeInput(...).copyWith(id: 12, name: "My name")
  /// ```
  LicenceTypeInput call({
    LocalizedText name,
    bool? active,
    LocalizedText? issuedBy,
    bool? asksNumber,
    bool? asksExpiry,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLicenceTypeInput.copyWith(...)` or call `instanceOfLicenceTypeInput.copyWith.fieldName(value)` for a single field.
class _$LicenceTypeInputCWProxyImpl implements _$LicenceTypeInputCWProxy {
  const _$LicenceTypeInputCWProxyImpl(this._value);

  final LicenceTypeInput _value;

  @override
  LicenceTypeInput name(LocalizedText name) => call(name: name);

  @override
  LicenceTypeInput active(bool? active) => call(active: active);

  @override
  LicenceTypeInput issuedBy(LocalizedText? issuedBy) =>
      call(issuedBy: issuedBy);

  @override
  LicenceTypeInput asksNumber(bool? asksNumber) => call(asksNumber: asksNumber);

  @override
  LicenceTypeInput asksExpiry(bool? asksExpiry) => call(asksExpiry: asksExpiry);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceTypeInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceTypeInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LicenceTypeInput call({
    Object? name = const $CopyWithPlaceholder(),
    Object? active = const $CopyWithPlaceholder(),
    Object? issuedBy = const $CopyWithPlaceholder(),
    Object? asksNumber = const $CopyWithPlaceholder(),
    Object? asksExpiry = const $CopyWithPlaceholder(),
  }) {
    return LicenceTypeInput(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as LocalizedText,
      active: active == const $CopyWithPlaceholder()
          ? _value.active
          // ignore: cast_nullable_to_non_nullable
          : active as bool?,
      issuedBy: issuedBy == const $CopyWithPlaceholder()
          ? _value.issuedBy
          // ignore: cast_nullable_to_non_nullable
          : issuedBy as LocalizedText?,
      asksNumber: asksNumber == const $CopyWithPlaceholder()
          ? _value.asksNumber
          // ignore: cast_nullable_to_non_nullable
          : asksNumber as bool?,
      asksExpiry: asksExpiry == const $CopyWithPlaceholder()
          ? _value.asksExpiry
          // ignore: cast_nullable_to_non_nullable
          : asksExpiry as bool?,
    );
  }
}

extension $LicenceTypeInputCopyWith on LicenceTypeInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLicenceTypeInput.copyWith(...)` or `instanceOfLicenceTypeInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LicenceTypeInputCWProxy get copyWith => _$LicenceTypeInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LicenceTypeInput _$LicenceTypeInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LicenceTypeInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name']);
      final val = LicenceTypeInput(
        name: $checkedConvert(
          'name',
          (v) => LocalizedText.fromJson(v as Map<String, dynamic>),
        ),
        active: $checkedConvert('active', (v) => v as bool?),
        issuedBy: $checkedConvert(
          'issuedBy',
          (v) => v == null
              ? null
              : LocalizedText.fromJson(v as Map<String, dynamic>),
        ),
        asksNumber: $checkedConvert('asksNumber', (v) => v as bool?),
        asksExpiry: $checkedConvert('asksExpiry', (v) => v as bool?),
      );
      return val;
    });

Map<String, dynamic> _$LicenceTypeInputToJson(LicenceTypeInput instance) =>
    <String, dynamic>{
      'name': instance.name.toJson(),
      'active': ?instance.active,
      'issuedBy': ?instance.issuedBy?.toJson(),
      'asksNumber': ?instance.asksNumber,
      'asksExpiry': ?instance.asksExpiry,
    };
