// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insights_services_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InsightsServicesInnerCWProxy {
  InsightsServicesInner serviceId(String serviceId);

  InsightsServicesInner name(LocalizedText name);

  InsightsServicesInner providers(int providers);

  InsightsServicesInner today(int today);

  InsightsServicesInner missed(int missed);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InsightsServicesInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InsightsServicesInner(...).copyWith(id: 12, name: "My name")
  /// ```
  InsightsServicesInner call({
    String serviceId,
    LocalizedText name,
    int providers,
    int today,
    int missed,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfInsightsServicesInner.copyWith(...)` or call `instanceOfInsightsServicesInner.copyWith.fieldName(value)` for a single field.
class _$InsightsServicesInnerCWProxyImpl
    implements _$InsightsServicesInnerCWProxy {
  const _$InsightsServicesInnerCWProxyImpl(this._value);

  final InsightsServicesInner _value;

  @override
  InsightsServicesInner serviceId(String serviceId) =>
      call(serviceId: serviceId);

  @override
  InsightsServicesInner name(LocalizedText name) => call(name: name);

  @override
  InsightsServicesInner providers(int providers) => call(providers: providers);

  @override
  InsightsServicesInner today(int today) => call(today: today);

  @override
  InsightsServicesInner missed(int missed) => call(missed: missed);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InsightsServicesInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InsightsServicesInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  InsightsServicesInner call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? providers = const $CopyWithPlaceholder(),
    Object? today = const $CopyWithPlaceholder(),
    Object? missed = const $CopyWithPlaceholder(),
  }) {
    return InsightsServicesInner(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as LocalizedText,
      providers: providers == const $CopyWithPlaceholder() || providers == null
          ? _value.providers
          // ignore: cast_nullable_to_non_nullable
          : providers as int,
      today: today == const $CopyWithPlaceholder() || today == null
          ? _value.today
          // ignore: cast_nullable_to_non_nullable
          : today as int,
      missed: missed == const $CopyWithPlaceholder() || missed == null
          ? _value.missed
          // ignore: cast_nullable_to_non_nullable
          : missed as int,
    );
  }
}

extension $InsightsServicesInnerCopyWith on InsightsServicesInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfInsightsServicesInner.copyWith(...)` or `instanceOfInsightsServicesInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InsightsServicesInnerCWProxy get copyWith =>
      _$InsightsServicesInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InsightsServicesInner _$InsightsServicesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('InsightsServicesInner', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['serviceId', 'name', 'providers', 'today', 'missed'],
  );
  final val = InsightsServicesInner(
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    name: $checkedConvert(
      'name',
      (v) => LocalizedText.fromJson(v as Map<String, dynamic>),
    ),
    providers: $checkedConvert('providers', (v) => (v as num).toInt()),
    today: $checkedConvert('today', (v) => (v as num).toInt()),
    missed: $checkedConvert('missed', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$InsightsServicesInnerToJson(
  InsightsServicesInner instance,
) => <String, dynamic>{
  'serviceId': instance.serviceId,
  'name': instance.name.toJson(),
  'providers': instance.providers,
  'today': instance.today,
  'missed': instance.missed,
};
