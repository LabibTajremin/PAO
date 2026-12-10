// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_profile_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerProfileUpdateCWProxy {
  CustomerProfileUpdate name(String name);

  CustomerProfileUpdate photoMediaId(String? photoMediaId);

  CustomerProfileUpdate language(Language language);

  CustomerProfileUpdate gender(CustomerGender? gender);

  CustomerProfileUpdate dateOfBirth(String? dateOfBirth);

  CustomerProfileUpdate email(String? email);

  CustomerProfileUpdate presentAddress(String? presentAddress);

  CustomerProfileUpdate permanentAddress(String? permanentAddress);

  CustomerProfileUpdate nidNumber(String? nidNumber);

  CustomerProfileUpdate selfieMediaId(String? selfieMediaId);

  CustomerProfileUpdate nidFrontMediaId(String? nidFrontMediaId);

  CustomerProfileUpdate nidBackMediaId(String? nidBackMediaId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerProfileUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerProfileUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerProfileUpdate call({
    String name,
    String? photoMediaId,
    Language language,
    CustomerGender? gender,
    String? dateOfBirth,
    String? email,
    String? presentAddress,
    String? permanentAddress,
    String? nidNumber,
    String? selfieMediaId,
    String? nidFrontMediaId,
    String? nidBackMediaId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerProfileUpdate.copyWith(...)` or call `instanceOfCustomerProfileUpdate.copyWith.fieldName(value)` for a single field.
class _$CustomerProfileUpdateCWProxyImpl
    implements _$CustomerProfileUpdateCWProxy {
  const _$CustomerProfileUpdateCWProxyImpl(this._value);

  final CustomerProfileUpdate _value;

  @override
  CustomerProfileUpdate name(String name) => call(name: name);

  @override
  CustomerProfileUpdate photoMediaId(String? photoMediaId) =>
      call(photoMediaId: photoMediaId);

  @override
  CustomerProfileUpdate language(Language language) => call(language: language);

  @override
  CustomerProfileUpdate gender(CustomerGender? gender) => call(gender: gender);

  @override
  CustomerProfileUpdate dateOfBirth(String? dateOfBirth) =>
      call(dateOfBirth: dateOfBirth);

  @override
  CustomerProfileUpdate email(String? email) => call(email: email);

  @override
  CustomerProfileUpdate presentAddress(String? presentAddress) =>
      call(presentAddress: presentAddress);

  @override
  CustomerProfileUpdate permanentAddress(String? permanentAddress) =>
      call(permanentAddress: permanentAddress);

  @override
  CustomerProfileUpdate nidNumber(String? nidNumber) =>
      call(nidNumber: nidNumber);

  @override
  CustomerProfileUpdate selfieMediaId(String? selfieMediaId) =>
      call(selfieMediaId: selfieMediaId);

  @override
  CustomerProfileUpdate nidFrontMediaId(String? nidFrontMediaId) =>
      call(nidFrontMediaId: nidFrontMediaId);

  @override
  CustomerProfileUpdate nidBackMediaId(String? nidBackMediaId) =>
      call(nidBackMediaId: nidBackMediaId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerProfileUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerProfileUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerProfileUpdate call({
    Object? name = const $CopyWithPlaceholder(),
    Object? photoMediaId = const $CopyWithPlaceholder(),
    Object? language = const $CopyWithPlaceholder(),
    Object? gender = const $CopyWithPlaceholder(),
    Object? dateOfBirth = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? presentAddress = const $CopyWithPlaceholder(),
    Object? permanentAddress = const $CopyWithPlaceholder(),
    Object? nidNumber = const $CopyWithPlaceholder(),
    Object? selfieMediaId = const $CopyWithPlaceholder(),
    Object? nidFrontMediaId = const $CopyWithPlaceholder(),
    Object? nidBackMediaId = const $CopyWithPlaceholder(),
  }) {
    return CustomerProfileUpdate(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      photoMediaId: photoMediaId == const $CopyWithPlaceholder()
          ? _value.photoMediaId
          // ignore: cast_nullable_to_non_nullable
          : photoMediaId as String?,
      language: language == const $CopyWithPlaceholder() || language == null
          ? _value.language
          // ignore: cast_nullable_to_non_nullable
          : language as Language,
      gender: gender == const $CopyWithPlaceholder()
          ? _value.gender
          // ignore: cast_nullable_to_non_nullable
          : gender as CustomerGender?,
      dateOfBirth: dateOfBirth == const $CopyWithPlaceholder()
          ? _value.dateOfBirth
          // ignore: cast_nullable_to_non_nullable
          : dateOfBirth as String?,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String?,
      presentAddress: presentAddress == const $CopyWithPlaceholder()
          ? _value.presentAddress
          // ignore: cast_nullable_to_non_nullable
          : presentAddress as String?,
      permanentAddress: permanentAddress == const $CopyWithPlaceholder()
          ? _value.permanentAddress
          // ignore: cast_nullable_to_non_nullable
          : permanentAddress as String?,
      nidNumber: nidNumber == const $CopyWithPlaceholder()
          ? _value.nidNumber
          // ignore: cast_nullable_to_non_nullable
          : nidNumber as String?,
      selfieMediaId: selfieMediaId == const $CopyWithPlaceholder()
          ? _value.selfieMediaId
          // ignore: cast_nullable_to_non_nullable
          : selfieMediaId as String?,
      nidFrontMediaId: nidFrontMediaId == const $CopyWithPlaceholder()
          ? _value.nidFrontMediaId
          // ignore: cast_nullable_to_non_nullable
          : nidFrontMediaId as String?,
      nidBackMediaId: nidBackMediaId == const $CopyWithPlaceholder()
          ? _value.nidBackMediaId
          // ignore: cast_nullable_to_non_nullable
          : nidBackMediaId as String?,
    );
  }
}

extension $CustomerProfileUpdateCopyWith on CustomerProfileUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerProfileUpdate.copyWith(...)` or `instanceOfCustomerProfileUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerProfileUpdateCWProxy get copyWith =>
      _$CustomerProfileUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerProfileUpdate _$CustomerProfileUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerProfileUpdate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'language']);
  final val = CustomerProfileUpdate(
    name: $checkedConvert('name', (v) => v as String),
    photoMediaId: $checkedConvert('photoMediaId', (v) => v as String?),
    language: $checkedConvert(
      'language',
      (v) => $enumDecode(_$LanguageEnumMap, v),
    ),
    gender: $checkedConvert(
      'gender',
      (v) => $enumDecodeNullable(_$CustomerGenderEnumMap, v),
    ),
    dateOfBirth: $checkedConvert('dateOfBirth', (v) => v as String?),
    email: $checkedConvert('email', (v) => v as String?),
    presentAddress: $checkedConvert('presentAddress', (v) => v as String?),
    permanentAddress: $checkedConvert('permanentAddress', (v) => v as String?),
    nidNumber: $checkedConvert('nidNumber', (v) => v as String?),
    selfieMediaId: $checkedConvert('selfieMediaId', (v) => v as String?),
    nidFrontMediaId: $checkedConvert('nidFrontMediaId', (v) => v as String?),
    nidBackMediaId: $checkedConvert('nidBackMediaId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CustomerProfileUpdateToJson(
  CustomerProfileUpdate instance,
) => <String, dynamic>{
  'name': instance.name,
  'photoMediaId': ?instance.photoMediaId,
  'language': _$LanguageEnumMap[instance.language]!,
  'gender': ?_$CustomerGenderEnumMap[instance.gender],
  'dateOfBirth': ?instance.dateOfBirth,
  'email': ?instance.email,
  'presentAddress': ?instance.presentAddress,
  'permanentAddress': ?instance.permanentAddress,
  'nidNumber': ?instance.nidNumber,
  'selfieMediaId': ?instance.selfieMediaId,
  'nidFrontMediaId': ?instance.nidFrontMediaId,
  'nidBackMediaId': ?instance.nidBackMediaId,
};

const _$LanguageEnumMap = {Language.en: 'en', Language.bn: 'bn'};

const _$CustomerGenderEnumMap = {
  CustomerGender.male: 'male',
  CustomerGender.female: 'female',
};
