// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campaign.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CampaignCWProxy {
  Campaign id(String id);

  Campaign input(CampaignInput input);

  Campaign status(CampaignStatusEnum status);

  Campaign recipients(int recipients);

  Campaign createdAt(DateTime createdAt);

  Campaign sentAt(DateTime? sentAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Campaign(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Campaign(...).copyWith(id: 12, name: "My name")
  /// ```
  Campaign call({
    String id,
    CampaignInput input,
    CampaignStatusEnum status,
    int recipients,
    DateTime createdAt,
    DateTime? sentAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCampaign.copyWith(...)` or call `instanceOfCampaign.copyWith.fieldName(value)` for a single field.
class _$CampaignCWProxyImpl implements _$CampaignCWProxy {
  const _$CampaignCWProxyImpl(this._value);

  final Campaign _value;

  @override
  Campaign id(String id) => call(id: id);

  @override
  Campaign input(CampaignInput input) => call(input: input);

  @override
  Campaign status(CampaignStatusEnum status) => call(status: status);

  @override
  Campaign recipients(int recipients) => call(recipients: recipients);

  @override
  Campaign createdAt(DateTime createdAt) => call(createdAt: createdAt);

  @override
  Campaign sentAt(DateTime? sentAt) => call(sentAt: sentAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Campaign(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Campaign(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Campaign call({
    Object? id = const $CopyWithPlaceholder(),
    Object? input = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? recipients = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? sentAt = const $CopyWithPlaceholder(),
  }) {
    return Campaign(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      input: input == const $CopyWithPlaceholder() || input == null
          ? _value.input
          // ignore: cast_nullable_to_non_nullable
          : input as CampaignInput,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CampaignStatusEnum,
      recipients:
          recipients == const $CopyWithPlaceholder() || recipients == null
          ? _value.recipients
          // ignore: cast_nullable_to_non_nullable
          : recipients as int,
      createdAt: createdAt == const $CopyWithPlaceholder() || createdAt == null
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      sentAt: sentAt == const $CopyWithPlaceholder()
          ? _value.sentAt
          // ignore: cast_nullable_to_non_nullable
          : sentAt as DateTime?,
    );
  }
}

extension $CampaignCopyWith on Campaign {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCampaign.copyWith(...)` or `instanceOfCampaign.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CampaignCWProxy get copyWith => _$CampaignCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Campaign _$CampaignFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('Campaign', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'input', 'status', 'recipients', 'createdAt'],
  );
  final val = Campaign(
    id: $checkedConvert('id', (v) => v as String),
    input: $checkedConvert(
      'input',
      (v) => CampaignInput.fromJson(v as Map<String, dynamic>),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$CampaignStatusEnumEnumMap, v),
    ),
    recipients: $checkedConvert('recipients', (v) => (v as num).toInt()),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
    sentAt: $checkedConvert(
      'sentAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$CampaignToJson(Campaign instance) => <String, dynamic>{
  'id': instance.id,
  'input': instance.input.toJson(),
  'status': _$CampaignStatusEnumEnumMap[instance.status]!,
  'recipients': instance.recipients,
  'createdAt': instance.createdAt.toIso8601String(),
  'sentAt': ?instance.sentAt?.toIso8601String(),
};

const _$CampaignStatusEnumEnumMap = {
  CampaignStatusEnum.draft: 'draft',
  CampaignStatusEnum.scheduled: 'scheduled',
  CampaignStatusEnum.sent: 'sent',
};
