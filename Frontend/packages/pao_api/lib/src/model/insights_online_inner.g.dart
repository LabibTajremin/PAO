// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insights_online_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InsightsOnlineInnerCWProxy {
  InsightsOnlineInner providerId(String providerId);

  InsightsOnlineInner name(String name);

  InsightsOnlineInner seconds(int seconds);

  InsightsOnlineInner jobs(int jobs);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InsightsOnlineInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InsightsOnlineInner(...).copyWith(id: 12, name: "My name")
  /// ```
  InsightsOnlineInner call({
    String providerId,
    String name,
    int seconds,
    int jobs,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfInsightsOnlineInner.copyWith(...)` or call `instanceOfInsightsOnlineInner.copyWith.fieldName(value)` for a single field.
class _$InsightsOnlineInnerCWProxyImpl implements _$InsightsOnlineInnerCWProxy {
  const _$InsightsOnlineInnerCWProxyImpl(this._value);

  final InsightsOnlineInner _value;

  @override
  InsightsOnlineInner providerId(String providerId) =>
      call(providerId: providerId);

  @override
  InsightsOnlineInner name(String name) => call(name: name);

  @override
  InsightsOnlineInner seconds(int seconds) => call(seconds: seconds);

  @override
  InsightsOnlineInner jobs(int jobs) => call(jobs: jobs);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InsightsOnlineInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InsightsOnlineInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  InsightsOnlineInner call({
    Object? providerId = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? seconds = const $CopyWithPlaceholder(),
    Object? jobs = const $CopyWithPlaceholder(),
  }) {
    return InsightsOnlineInner(
      providerId:
          providerId == const $CopyWithPlaceholder() || providerId == null
          ? _value.providerId
          // ignore: cast_nullable_to_non_nullable
          : providerId as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      seconds: seconds == const $CopyWithPlaceholder() || seconds == null
          ? _value.seconds
          // ignore: cast_nullable_to_non_nullable
          : seconds as int,
      jobs: jobs == const $CopyWithPlaceholder() || jobs == null
          ? _value.jobs
          // ignore: cast_nullable_to_non_nullable
          : jobs as int,
    );
  }
}

extension $InsightsOnlineInnerCopyWith on InsightsOnlineInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfInsightsOnlineInner.copyWith(...)` or `instanceOfInsightsOnlineInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InsightsOnlineInnerCWProxy get copyWith =>
      _$InsightsOnlineInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InsightsOnlineInner _$InsightsOnlineInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('InsightsOnlineInner', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['providerId', 'name', 'seconds', 'jobs'],
      );
      final val = InsightsOnlineInner(
        providerId: $checkedConvert('providerId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        seconds: $checkedConvert('seconds', (v) => (v as num).toInt()),
        jobs: $checkedConvert('jobs', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$InsightsOnlineInnerToJson(
  InsightsOnlineInner instance,
) => <String, dynamic>{
  'providerId': instance.providerId,
  'name': instance.name,
  'seconds': instance.seconds,
  'jobs': instance.jobs,
};
