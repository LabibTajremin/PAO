// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campaign_preview.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CampaignPreviewCWProxy {
  CampaignPreview matches(int matches);

  CampaignPreview sample(CampaignSample? sample);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CampaignPreview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CampaignPreview(...).copyWith(id: 12, name: "My name")
  /// ```
  CampaignPreview call({int matches, CampaignSample? sample});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCampaignPreview.copyWith(...)` or call `instanceOfCampaignPreview.copyWith.fieldName(value)` for a single field.
class _$CampaignPreviewCWProxyImpl implements _$CampaignPreviewCWProxy {
  const _$CampaignPreviewCWProxyImpl(this._value);

  final CampaignPreview _value;

  @override
  CampaignPreview matches(int matches) => call(matches: matches);

  @override
  CampaignPreview sample(CampaignSample? sample) => call(sample: sample);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CampaignPreview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CampaignPreview(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CampaignPreview call({
    Object? matches = const $CopyWithPlaceholder(),
    Object? sample = const $CopyWithPlaceholder(),
  }) {
    return CampaignPreview(
      matches: matches == const $CopyWithPlaceholder() || matches == null
          ? _value.matches
          // ignore: cast_nullable_to_non_nullable
          : matches as int,
      sample: sample == const $CopyWithPlaceholder()
          ? _value.sample
          // ignore: cast_nullable_to_non_nullable
          : sample as CampaignSample?,
    );
  }
}

extension $CampaignPreviewCopyWith on CampaignPreview {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCampaignPreview.copyWith(...)` or `instanceOfCampaignPreview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CampaignPreviewCWProxy get copyWith => _$CampaignPreviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CampaignPreview _$CampaignPreviewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CampaignPreview', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['matches']);
      final val = CampaignPreview(
        matches: $checkedConvert('matches', (v) => (v as num).toInt()),
        sample: $checkedConvert(
          'sample',
          (v) => v == null
              ? null
              : CampaignSample.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CampaignPreviewToJson(CampaignPreview instance) =>
    <String, dynamic>{
      'matches': instance.matches,
      'sample': ?instance.sample?.toJson(),
    };
