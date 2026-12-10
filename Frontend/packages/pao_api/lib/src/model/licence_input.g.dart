// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'licence_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LicenceInputCWProxy {
  LicenceInput number(String number);

  LicenceInput expiresOn(String expiresOn);

  LicenceInput mediaIds(List<String> mediaIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceInput(...).copyWith(id: 12, name: "My name")
  /// ```
  LicenceInput call({String number, String expiresOn, List<String> mediaIds});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLicenceInput.copyWith(...)` or call `instanceOfLicenceInput.copyWith.fieldName(value)` for a single field.
class _$LicenceInputCWProxyImpl implements _$LicenceInputCWProxy {
  const _$LicenceInputCWProxyImpl(this._value);

  final LicenceInput _value;

  @override
  LicenceInput number(String number) => call(number: number);

  @override
  LicenceInput expiresOn(String expiresOn) => call(expiresOn: expiresOn);

  @override
  LicenceInput mediaIds(List<String> mediaIds) => call(mediaIds: mediaIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LicenceInput call({
    Object? number = const $CopyWithPlaceholder(),
    Object? expiresOn = const $CopyWithPlaceholder(),
    Object? mediaIds = const $CopyWithPlaceholder(),
  }) {
    return LicenceInput(
      number: number == const $CopyWithPlaceholder() || number == null
          ? _value.number
          // ignore: cast_nullable_to_non_nullable
          : number as String,
      expiresOn: expiresOn == const $CopyWithPlaceholder() || expiresOn == null
          ? _value.expiresOn
          // ignore: cast_nullable_to_non_nullable
          : expiresOn as String,
      mediaIds: mediaIds == const $CopyWithPlaceholder() || mediaIds == null
          ? _value.mediaIds
          // ignore: cast_nullable_to_non_nullable
          : mediaIds as List<String>,
    );
  }
}

extension $LicenceInputCopyWith on LicenceInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLicenceInput.copyWith(...)` or `instanceOfLicenceInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LicenceInputCWProxy get copyWith => _$LicenceInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LicenceInput _$LicenceInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LicenceInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['number', 'expiresOn', 'mediaIds']);
      final val = LicenceInput(
        number: $checkedConvert('number', (v) => v as String),
        expiresOn: $checkedConvert('expiresOn', (v) => v as String),
        mediaIds: $checkedConvert(
          'mediaIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LicenceInputToJson(LicenceInput instance) =>
    <String, dynamic>{
      'number': instance.number,
      'expiresOn': instance.expiresOn,
      'mediaIds': instance.mediaIds,
    };
