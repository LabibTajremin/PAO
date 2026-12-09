// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insights_today.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InsightsTodayCWProxy {
  InsightsToday requested(int requested);

  InsightsToday completed(int completed);

  InsightsToday missed(int missed);

  InsightsToday onlineNow(int onlineNow);

  InsightsToday averageOnlineSeconds(int averageOnlineSeconds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InsightsToday(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InsightsToday(...).copyWith(id: 12, name: "My name")
  /// ```
  InsightsToday call({
    int requested,
    int completed,
    int missed,
    int onlineNow,
    int averageOnlineSeconds,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfInsightsToday.copyWith(...)` or call `instanceOfInsightsToday.copyWith.fieldName(value)` for a single field.
class _$InsightsTodayCWProxyImpl implements _$InsightsTodayCWProxy {
  const _$InsightsTodayCWProxyImpl(this._value);

  final InsightsToday _value;

  @override
  InsightsToday requested(int requested) => call(requested: requested);

  @override
  InsightsToday completed(int completed) => call(completed: completed);

  @override
  InsightsToday missed(int missed) => call(missed: missed);

  @override
  InsightsToday onlineNow(int onlineNow) => call(onlineNow: onlineNow);

  @override
  InsightsToday averageOnlineSeconds(int averageOnlineSeconds) =>
      call(averageOnlineSeconds: averageOnlineSeconds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InsightsToday(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InsightsToday(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  InsightsToday call({
    Object? requested = const $CopyWithPlaceholder(),
    Object? completed = const $CopyWithPlaceholder(),
    Object? missed = const $CopyWithPlaceholder(),
    Object? onlineNow = const $CopyWithPlaceholder(),
    Object? averageOnlineSeconds = const $CopyWithPlaceholder(),
  }) {
    return InsightsToday(
      requested: requested == const $CopyWithPlaceholder() || requested == null
          ? _value.requested
          // ignore: cast_nullable_to_non_nullable
          : requested as int,
      completed: completed == const $CopyWithPlaceholder() || completed == null
          ? _value.completed
          // ignore: cast_nullable_to_non_nullable
          : completed as int,
      missed: missed == const $CopyWithPlaceholder() || missed == null
          ? _value.missed
          // ignore: cast_nullable_to_non_nullable
          : missed as int,
      onlineNow: onlineNow == const $CopyWithPlaceholder() || onlineNow == null
          ? _value.onlineNow
          // ignore: cast_nullable_to_non_nullable
          : onlineNow as int,
      averageOnlineSeconds:
          averageOnlineSeconds == const $CopyWithPlaceholder() ||
              averageOnlineSeconds == null
          ? _value.averageOnlineSeconds
          // ignore: cast_nullable_to_non_nullable
          : averageOnlineSeconds as int,
    );
  }
}

extension $InsightsTodayCopyWith on InsightsToday {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfInsightsToday.copyWith(...)` or `instanceOfInsightsToday.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InsightsTodayCWProxy get copyWith => _$InsightsTodayCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InsightsToday _$InsightsTodayFromJson(Map<String, dynamic> json) =>
    $checkedCreate('InsightsToday', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'requested',
          'completed',
          'missed',
          'onlineNow',
          'averageOnlineSeconds',
        ],
      );
      final val = InsightsToday(
        requested: $checkedConvert('requested', (v) => (v as num).toInt()),
        completed: $checkedConvert('completed', (v) => (v as num).toInt()),
        missed: $checkedConvert('missed', (v) => (v as num).toInt()),
        onlineNow: $checkedConvert('onlineNow', (v) => (v as num).toInt()),
        averageOnlineSeconds: $checkedConvert(
          'averageOnlineSeconds',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$InsightsTodayToJson(InsightsToday instance) =>
    <String, dynamic>{
      'requested': instance.requested,
      'completed': instance.completed,
      'missed': instance.missed,
      'onlineNow': instance.onlineNow,
      'averageOnlineSeconds': instance.averageOnlineSeconds,
    };
