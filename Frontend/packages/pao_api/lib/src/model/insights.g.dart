// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insights.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InsightsCWProxy {
  Insights today(InsightsToday today);

  Insights busyHours(List<int> busyHours);

  Insights services(List<InsightsServicesInner> services);

  Insights areas(List<InsightsAreasInner> areas);

  Insights online(List<InsightsOnlineInner> online);

  Insights generatedAt(DateTime generatedAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Insights(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Insights(...).copyWith(id: 12, name: "My name")
  /// ```
  Insights call({
    InsightsToday today,
    List<int> busyHours,
    List<InsightsServicesInner> services,
    List<InsightsAreasInner> areas,
    List<InsightsOnlineInner> online,
    DateTime generatedAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfInsights.copyWith(...)` or call `instanceOfInsights.copyWith.fieldName(value)` for a single field.
class _$InsightsCWProxyImpl implements _$InsightsCWProxy {
  const _$InsightsCWProxyImpl(this._value);

  final Insights _value;

  @override
  Insights today(InsightsToday today) => call(today: today);

  @override
  Insights busyHours(List<int> busyHours) => call(busyHours: busyHours);

  @override
  Insights services(List<InsightsServicesInner> services) =>
      call(services: services);

  @override
  Insights areas(List<InsightsAreasInner> areas) => call(areas: areas);

  @override
  Insights online(List<InsightsOnlineInner> online) => call(online: online);

  @override
  Insights generatedAt(DateTime generatedAt) => call(generatedAt: generatedAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Insights(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Insights(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Insights call({
    Object? today = const $CopyWithPlaceholder(),
    Object? busyHours = const $CopyWithPlaceholder(),
    Object? services = const $CopyWithPlaceholder(),
    Object? areas = const $CopyWithPlaceholder(),
    Object? online = const $CopyWithPlaceholder(),
    Object? generatedAt = const $CopyWithPlaceholder(),
  }) {
    return Insights(
      today: today == const $CopyWithPlaceholder() || today == null
          ? _value.today
          // ignore: cast_nullable_to_non_nullable
          : today as InsightsToday,
      busyHours: busyHours == const $CopyWithPlaceholder() || busyHours == null
          ? _value.busyHours
          // ignore: cast_nullable_to_non_nullable
          : busyHours as List<int>,
      services: services == const $CopyWithPlaceholder() || services == null
          ? _value.services
          // ignore: cast_nullable_to_non_nullable
          : services as List<InsightsServicesInner>,
      areas: areas == const $CopyWithPlaceholder() || areas == null
          ? _value.areas
          // ignore: cast_nullable_to_non_nullable
          : areas as List<InsightsAreasInner>,
      online: online == const $CopyWithPlaceholder() || online == null
          ? _value.online
          // ignore: cast_nullable_to_non_nullable
          : online as List<InsightsOnlineInner>,
      generatedAt:
          generatedAt == const $CopyWithPlaceholder() || generatedAt == null
          ? _value.generatedAt
          // ignore: cast_nullable_to_non_nullable
          : generatedAt as DateTime,
    );
  }
}

extension $InsightsCopyWith on Insights {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfInsights.copyWith(...)` or `instanceOfInsights.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InsightsCWProxy get copyWith => _$InsightsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Insights _$InsightsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Insights', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'today',
      'busyHours',
      'services',
      'areas',
      'online',
      'generatedAt',
    ],
  );
  final val = Insights(
    today: $checkedConvert(
      'today',
      (v) => InsightsToday.fromJson(v as Map<String, dynamic>),
    ),
    busyHours: $checkedConvert(
      'busyHours',
      (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
    ),
    services: $checkedConvert(
      'services',
      (v) => (v as List<dynamic>)
          .map((e) => InsightsServicesInner.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    areas: $checkedConvert(
      'areas',
      (v) => (v as List<dynamic>)
          .map((e) => InsightsAreasInner.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    online: $checkedConvert(
      'online',
      (v) => (v as List<dynamic>)
          .map((e) => InsightsOnlineInner.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    generatedAt: $checkedConvert(
      'generatedAt',
      (v) => DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$InsightsToJson(Insights instance) => <String, dynamic>{
  'today': instance.today.toJson(),
  'busyHours': instance.busyHours,
  'services': instance.services.map((e) => e.toJson()).toList(),
  'areas': instance.areas.map((e) => e.toJson()).toList(),
  'online': instance.online.map((e) => e.toJson()).toList(),
  'generatedAt': instance.generatedAt.toIso8601String(),
};
