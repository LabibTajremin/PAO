// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'licence.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LicenceCWProxy {
  Licence serviceId(String serviceId);

  Licence serviceName(LocalizedText serviceName);

  Licence requirement(LicenceRequirement requirement);

  Licence licenceName(LocalizedText licenceName);

  Licence asksNumber(bool asksNumber);

  Licence asksExpiry(bool asksExpiry);

  Licence status(LicenceStatus status);

  Licence expired(bool expired);

  Licence number(String? number);

  Licence expiresOn(String? expiresOn);

  Licence mediaIds(List<String> mediaIds);

  Licence rejectionReason(String? rejectionReason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Licence(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Licence(...).copyWith(id: 12, name: "My name")
  /// ```
  Licence call({
    String serviceId,
    LocalizedText serviceName,
    LicenceRequirement requirement,
    LocalizedText licenceName,
    bool asksNumber,
    bool asksExpiry,
    LicenceStatus status,
    bool expired,
    String? number,
    String? expiresOn,
    List<String> mediaIds,
    String? rejectionReason,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLicence.copyWith(...)` or call `instanceOfLicence.copyWith.fieldName(value)` for a single field.
class _$LicenceCWProxyImpl implements _$LicenceCWProxy {
  const _$LicenceCWProxyImpl(this._value);

  final Licence _value;

  @override
  Licence serviceId(String serviceId) => call(serviceId: serviceId);

  @override
  Licence serviceName(LocalizedText serviceName) =>
      call(serviceName: serviceName);

  @override
  Licence requirement(LicenceRequirement requirement) =>
      call(requirement: requirement);

  @override
  Licence licenceName(LocalizedText licenceName) =>
      call(licenceName: licenceName);

  @override
  Licence asksNumber(bool asksNumber) => call(asksNumber: asksNumber);

  @override
  Licence asksExpiry(bool asksExpiry) => call(asksExpiry: asksExpiry);

  @override
  Licence status(LicenceStatus status) => call(status: status);

  @override
  Licence expired(bool expired) => call(expired: expired);

  @override
  Licence number(String? number) => call(number: number);

  @override
  Licence expiresOn(String? expiresOn) => call(expiresOn: expiresOn);

  @override
  Licence mediaIds(List<String> mediaIds) => call(mediaIds: mediaIds);

  @override
  Licence rejectionReason(String? rejectionReason) =>
      call(rejectionReason: rejectionReason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Licence(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Licence(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Licence call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? requirement = const $CopyWithPlaceholder(),
    Object? licenceName = const $CopyWithPlaceholder(),
    Object? asksNumber = const $CopyWithPlaceholder(),
    Object? asksExpiry = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? expired = const $CopyWithPlaceholder(),
    Object? number = const $CopyWithPlaceholder(),
    Object? expiresOn = const $CopyWithPlaceholder(),
    Object? mediaIds = const $CopyWithPlaceholder(),
    Object? rejectionReason = const $CopyWithPlaceholder(),
  }) {
    return Licence(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      serviceName:
          serviceName == const $CopyWithPlaceholder() || serviceName == null
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as LocalizedText,
      requirement:
          requirement == const $CopyWithPlaceholder() || requirement == null
          ? _value.requirement
          // ignore: cast_nullable_to_non_nullable
          : requirement as LicenceRequirement,
      licenceName:
          licenceName == const $CopyWithPlaceholder() || licenceName == null
          ? _value.licenceName
          // ignore: cast_nullable_to_non_nullable
          : licenceName as LocalizedText,
      asksNumber:
          asksNumber == const $CopyWithPlaceholder() || asksNumber == null
          ? _value.asksNumber
          // ignore: cast_nullable_to_non_nullable
          : asksNumber as bool,
      asksExpiry:
          asksExpiry == const $CopyWithPlaceholder() || asksExpiry == null
          ? _value.asksExpiry
          // ignore: cast_nullable_to_non_nullable
          : asksExpiry as bool,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as LicenceStatus,
      expired: expired == const $CopyWithPlaceholder() || expired == null
          ? _value.expired
          // ignore: cast_nullable_to_non_nullable
          : expired as bool,
      number: number == const $CopyWithPlaceholder()
          ? _value.number
          // ignore: cast_nullable_to_non_nullable
          : number as String?,
      expiresOn: expiresOn == const $CopyWithPlaceholder()
          ? _value.expiresOn
          // ignore: cast_nullable_to_non_nullable
          : expiresOn as String?,
      mediaIds: mediaIds == const $CopyWithPlaceholder() || mediaIds == null
          ? _value.mediaIds
          // ignore: cast_nullable_to_non_nullable
          : mediaIds as List<String>,
      rejectionReason: rejectionReason == const $CopyWithPlaceholder()
          ? _value.rejectionReason
          // ignore: cast_nullable_to_non_nullable
          : rejectionReason as String?,
    );
  }
}

extension $LicenceCopyWith on Licence {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLicence.copyWith(...)` or `instanceOfLicence.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LicenceCWProxy get copyWith => _$LicenceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Licence _$LicenceFromJson(Map<String, dynamic> json) => $checkedCreate(
  'Licence',
  json,
  ($checkedConvert) {
    $checkKeys(
      json,
      requiredKeys: const [
        'serviceId',
        'serviceName',
        'requirement',
        'licenceName',
        'asksNumber',
        'asksExpiry',
        'status',
        'expired',
        'mediaIds',
      ],
    );
    final val = Licence(
      serviceId: $checkedConvert('serviceId', (v) => v as String),
      serviceName: $checkedConvert(
        'serviceName',
        (v) => LocalizedText.fromJson(v as Map<String, dynamic>),
      ),
      requirement: $checkedConvert(
        'requirement',
        (v) => $enumDecode(_$LicenceRequirementEnumMap, v),
      ),
      licenceName: $checkedConvert(
        'licenceName',
        (v) => LocalizedText.fromJson(v as Map<String, dynamic>),
      ),
      asksNumber: $checkedConvert('asksNumber', (v) => v as bool),
      asksExpiry: $checkedConvert('asksExpiry', (v) => v as bool),
      status: $checkedConvert(
        'status',
        (v) => $enumDecode(_$LicenceStatusEnumMap, v),
      ),
      expired: $checkedConvert('expired', (v) => v as bool),
      number: $checkedConvert('number', (v) => v as String?),
      expiresOn: $checkedConvert('expiresOn', (v) => v as String?),
      mediaIds: $checkedConvert(
        'mediaIds',
        (v) => (v as List<dynamic>).map((e) => e as String).toList(),
      ),
      rejectionReason: $checkedConvert('rejectionReason', (v) => v as String?),
    );
    return val;
  },
);

Map<String, dynamic> _$LicenceToJson(Licence instance) => <String, dynamic>{
  'serviceId': instance.serviceId,
  'serviceName': instance.serviceName.toJson(),
  'requirement': _$LicenceRequirementEnumMap[instance.requirement]!,
  'licenceName': instance.licenceName.toJson(),
  'asksNumber': instance.asksNumber,
  'asksExpiry': instance.asksExpiry,
  'status': _$LicenceStatusEnumMap[instance.status]!,
  'expired': instance.expired,
  'number': ?instance.number,
  'expiresOn': ?instance.expiresOn,
  'mediaIds': instance.mediaIds,
  'rejectionReason': ?instance.rejectionReason,
};

const _$LicenceRequirementEnumMap = {
  LicenceRequirement.off: 'off',
  LicenceRequirement.optional: 'optional',
  LicenceRequirement.required_: 'required',
};

const _$LicenceStatusEnumMap = {
  LicenceStatus.missing: 'missing',
  LicenceStatus.pending: 'pending',
  LicenceStatus.approved: 'approved',
  LicenceStatus.rejected: 'rejected',
};
