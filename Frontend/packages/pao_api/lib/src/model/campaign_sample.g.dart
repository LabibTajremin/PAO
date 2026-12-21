// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campaign_sample.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CampaignSampleCWProxy {
  CampaignSample name(String name);

  CampaignSample title(String title);

  CampaignSample body(String body);

  CampaignSample code(String? code);

  CampaignSample expiresAt(DateTime? expiresAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CampaignSample(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CampaignSample(...).copyWith(id: 12, name: "My name")
  /// ```
  CampaignSample call({
    String name,
    String title,
    String body,
    String? code,
    DateTime? expiresAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCampaignSample.copyWith(...)` or call `instanceOfCampaignSample.copyWith.fieldName(value)` for a single field.
class _$CampaignSampleCWProxyImpl implements _$CampaignSampleCWProxy {
  const _$CampaignSampleCWProxyImpl(this._value);

  final CampaignSample _value;

  @override
  CampaignSample name(String name) => call(name: name);

  @override
  CampaignSample title(String title) => call(title: title);

  @override
  CampaignSample body(String body) => call(body: body);

  @override
  CampaignSample code(String? code) => call(code: code);

  @override
  CampaignSample expiresAt(DateTime? expiresAt) => call(expiresAt: expiresAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CampaignSample(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CampaignSample(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CampaignSample call({
    Object? name = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? body = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
  }) {
    return CampaignSample(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      title: title == const $CopyWithPlaceholder() || title == null
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      body: body == const $CopyWithPlaceholder() || body == null
          ? _value.body
          // ignore: cast_nullable_to_non_nullable
          : body as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String?,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as DateTime?,
    );
  }
}

extension $CampaignSampleCopyWith on CampaignSample {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCampaignSample.copyWith(...)` or `instanceOfCampaignSample.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CampaignSampleCWProxy get copyWith => _$CampaignSampleCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CampaignSample _$CampaignSampleFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CampaignSample', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'title', 'body']);
      final val = CampaignSample(
        name: $checkedConvert('name', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String),
        body: $checkedConvert('body', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String?),
        expiresAt: $checkedConvert(
          'expiresAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CampaignSampleToJson(CampaignSample instance) =>
    <String, dynamic>{
      'name': instance.name,
      'title': instance.title,
      'body': instance.body,
      'code': ?instance.code,
      'expiresAt': ?instance.expiresAt?.toIso8601String(),
    };
