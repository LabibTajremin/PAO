// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insights_areas_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InsightsAreasInnerCWProxy {
  InsightsAreasInner area(String area);

  InsightsAreasInner providers(int providers);

  InsightsAreasInner requests(int requests);

  InsightsAreasInner short(bool short);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InsightsAreasInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InsightsAreasInner(...).copyWith(id: 12, name: "My name")
  /// ```
  InsightsAreasInner call({
    String area,
    int providers,
    int requests,
    bool short,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfInsightsAreasInner.copyWith(...)` or call `instanceOfInsightsAreasInner.copyWith.fieldName(value)` for a single field.
class _$InsightsAreasInnerCWProxyImpl implements _$InsightsAreasInnerCWProxy {
  const _$InsightsAreasInnerCWProxyImpl(this._value);

  final InsightsAreasInner _value;

  @override
  InsightsAreasInner area(String area) => call(area: area);

  @override
  InsightsAreasInner providers(int providers) => call(providers: providers);

  @override
  InsightsAreasInner requests(int requests) => call(requests: requests);

  @override
  InsightsAreasInner short(bool short) => call(short: short);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InsightsAreasInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InsightsAreasInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  InsightsAreasInner call({
    Object? area = const $CopyWithPlaceholder(),
    Object? providers = const $CopyWithPlaceholder(),
    Object? requests = const $CopyWithPlaceholder(),
    Object? short = const $CopyWithPlaceholder(),
  }) {
    return InsightsAreasInner(
      area: area == const $CopyWithPlaceholder() || area == null
          ? _value.area
          // ignore: cast_nullable_to_non_nullable
          : area as String,
      providers: providers == const $CopyWithPlaceholder() || providers == null
          ? _value.providers
          // ignore: cast_nullable_to_non_nullable
          : providers as int,
      requests: requests == const $CopyWithPlaceholder() || requests == null
          ? _value.requests
          // ignore: cast_nullable_to_non_nullable
          : requests as int,
      short: short == const $CopyWithPlaceholder() || short == null
          ? _value.short
          // ignore: cast_nullable_to_non_nullable
          : short as bool,
    );
  }
}

extension $InsightsAreasInnerCopyWith on InsightsAreasInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfInsightsAreasInner.copyWith(...)` or `instanceOfInsightsAreasInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InsightsAreasInnerCWProxy get copyWith =>
      _$InsightsAreasInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InsightsAreasInner _$InsightsAreasInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('InsightsAreasInner', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['area', 'providers', 'requests', 'short'],
      );
      final val = InsightsAreasInner(
        area: $checkedConvert('area', (v) => v as String),
        providers: $checkedConvert('providers', (v) => (v as num).toInt()),
        requests: $checkedConvert('requests', (v) => (v as num).toInt()),
        short: $checkedConvert('short', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$InsightsAreasInnerToJson(InsightsAreasInner instance) =>
    <String, dynamic>{
      'area': instance.area,
      'providers': instance.providers,
      'requests': instance.requests,
      'short': instance.short,
    };
