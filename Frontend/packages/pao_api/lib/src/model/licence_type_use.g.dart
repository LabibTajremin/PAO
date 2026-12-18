// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'licence_type_use.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LicenceTypeUseCWProxy {
  LicenceTypeUse serviceId(String serviceId);

  LicenceTypeUse name(LocalizedText name);

  LicenceTypeUse requirement(LicenceRequirement requirement);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceTypeUse(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceTypeUse(...).copyWith(id: 12, name: "My name")
  /// ```
  LicenceTypeUse call({
    String serviceId,
    LocalizedText name,
    LicenceRequirement requirement,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLicenceTypeUse.copyWith(...)` or call `instanceOfLicenceTypeUse.copyWith.fieldName(value)` for a single field.
class _$LicenceTypeUseCWProxyImpl implements _$LicenceTypeUseCWProxy {
  const _$LicenceTypeUseCWProxyImpl(this._value);

  final LicenceTypeUse _value;

  @override
  LicenceTypeUse serviceId(String serviceId) => call(serviceId: serviceId);

  @override
  LicenceTypeUse name(LocalizedText name) => call(name: name);

  @override
  LicenceTypeUse requirement(LicenceRequirement requirement) =>
      call(requirement: requirement);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LicenceTypeUse(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LicenceTypeUse(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LicenceTypeUse call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? requirement = const $CopyWithPlaceholder(),
  }) {
    return LicenceTypeUse(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as LocalizedText,
      requirement:
          requirement == const $CopyWithPlaceholder() || requirement == null
          ? _value.requirement
          // ignore: cast_nullable_to_non_nullable
          : requirement as LicenceRequirement,
    );
  }
}

extension $LicenceTypeUseCopyWith on LicenceTypeUse {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLicenceTypeUse.copyWith(...)` or `instanceOfLicenceTypeUse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LicenceTypeUseCWProxy get copyWith => _$LicenceTypeUseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LicenceTypeUse _$LicenceTypeUseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LicenceTypeUse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['serviceId', 'name', 'requirement'],
      );
      final val = LicenceTypeUse(
        serviceId: $checkedConvert('serviceId', (v) => v as String),
        name: $checkedConvert(
          'name',
          (v) => LocalizedText.fromJson(v as Map<String, dynamic>),
        ),
        requirement: $checkedConvert(
          'requirement',
          (v) => $enumDecode(_$LicenceRequirementEnumMap, v),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LicenceTypeUseToJson(LicenceTypeUse instance) =>
    <String, dynamic>{
      'serviceId': instance.serviceId,
      'name': instance.name.toJson(),
      'requirement': _$LicenceRequirementEnumMap[instance.requirement]!,
    };

const _$LicenceRequirementEnumMap = {
  LicenceRequirement.off: 'off',
  LicenceRequirement.optional: 'optional',
  LicenceRequirement.required_: 'required',
};
