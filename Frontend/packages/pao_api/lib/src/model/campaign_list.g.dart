// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campaign_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CampaignListCWProxy {
  CampaignList items(List<Campaign> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CampaignList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CampaignList(...).copyWith(id: 12, name: "My name")
  /// ```
  CampaignList call({List<Campaign> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCampaignList.copyWith(...)` or call `instanceOfCampaignList.copyWith.fieldName(value)` for a single field.
class _$CampaignListCWProxyImpl implements _$CampaignListCWProxy {
  const _$CampaignListCWProxyImpl(this._value);

  final CampaignList _value;

  @override
  CampaignList items(List<Campaign> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CampaignList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CampaignList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CampaignList call({Object? items = const $CopyWithPlaceholder()}) {
    return CampaignList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Campaign>,
    );
  }
}

extension $CampaignListCopyWith on CampaignList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCampaignList.copyWith(...)` or `instanceOfCampaignList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CampaignListCWProxy get copyWith => _$CampaignListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CampaignList _$CampaignListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CampaignList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = CampaignList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Campaign.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CampaignListToJson(CampaignList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
