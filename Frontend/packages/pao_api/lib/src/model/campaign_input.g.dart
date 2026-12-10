// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campaign_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CampaignInputCWProxy {
  CampaignInput kind(InboxKind kind);

  CampaignInput title(String title);

  CampaignInput body(String body);

  CampaignInput discountPercent(int? discountPercent);

  CampaignInput discountCapPaisa(int? discountCapPaisa);

  CampaignInput codePrefix(String? codePrefix);

  CampaignInput offerDays(int? offerDays);

  CampaignInput audience(CampaignInputAudienceEnum audience);

  CampaignInput customerId(String? customerId);

  CampaignInput serviceId(String? serviceId);

  CampaignInput area(String? area);

  CampaignInput idleDays(int? idleDays);

  CampaignInput push(bool? push);

  CampaignInput sendAt(DateTime? sendAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CampaignInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CampaignInput(...).copyWith(id: 12, name: "My name")
  /// ```
  CampaignInput call({
    InboxKind kind,
    String title,
    String body,
    int? discountPercent,
    int? discountCapPaisa,
    String? codePrefix,
    int? offerDays,
    CampaignInputAudienceEnum audience,
    String? customerId,
    String? serviceId,
    String? area,
    int? idleDays,
    bool? push,
    DateTime? sendAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCampaignInput.copyWith(...)` or call `instanceOfCampaignInput.copyWith.fieldName(value)` for a single field.
class _$CampaignInputCWProxyImpl implements _$CampaignInputCWProxy {
  const _$CampaignInputCWProxyImpl(this._value);

  final CampaignInput _value;

  @override
  CampaignInput kind(InboxKind kind) => call(kind: kind);

  @override
  CampaignInput title(String title) => call(title: title);

  @override
  CampaignInput body(String body) => call(body: body);

  @override
  CampaignInput discountPercent(int? discountPercent) =>
      call(discountPercent: discountPercent);

  @override
  CampaignInput discountCapPaisa(int? discountCapPaisa) =>
      call(discountCapPaisa: discountCapPaisa);

  @override
  CampaignInput codePrefix(String? codePrefix) => call(codePrefix: codePrefix);

  @override
  CampaignInput offerDays(int? offerDays) => call(offerDays: offerDays);

  @override
  CampaignInput audience(CampaignInputAudienceEnum audience) =>
      call(audience: audience);

  @override
  CampaignInput customerId(String? customerId) => call(customerId: customerId);

  @override
  CampaignInput serviceId(String? serviceId) => call(serviceId: serviceId);

  @override
  CampaignInput area(String? area) => call(area: area);

  @override
  CampaignInput idleDays(int? idleDays) => call(idleDays: idleDays);

  @override
  CampaignInput push(bool? push) => call(push: push);

  @override
  CampaignInput sendAt(DateTime? sendAt) => call(sendAt: sendAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CampaignInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CampaignInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CampaignInput call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? body = const $CopyWithPlaceholder(),
    Object? discountPercent = const $CopyWithPlaceholder(),
    Object? discountCapPaisa = const $CopyWithPlaceholder(),
    Object? codePrefix = const $CopyWithPlaceholder(),
    Object? offerDays = const $CopyWithPlaceholder(),
    Object? audience = const $CopyWithPlaceholder(),
    Object? customerId = const $CopyWithPlaceholder(),
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? area = const $CopyWithPlaceholder(),
    Object? idleDays = const $CopyWithPlaceholder(),
    Object? push = const $CopyWithPlaceholder(),
    Object? sendAt = const $CopyWithPlaceholder(),
  }) {
    return CampaignInput(
      kind: kind == const $CopyWithPlaceholder() || kind == null
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as InboxKind,
      title: title == const $CopyWithPlaceholder() || title == null
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      body: body == const $CopyWithPlaceholder() || body == null
          ? _value.body
          // ignore: cast_nullable_to_non_nullable
          : body as String,
      discountPercent: discountPercent == const $CopyWithPlaceholder()
          ? _value.discountPercent
          // ignore: cast_nullable_to_non_nullable
          : discountPercent as int?,
      discountCapPaisa: discountCapPaisa == const $CopyWithPlaceholder()
          ? _value.discountCapPaisa
          // ignore: cast_nullable_to_non_nullable
          : discountCapPaisa as int?,
      codePrefix: codePrefix == const $CopyWithPlaceholder()
          ? _value.codePrefix
          // ignore: cast_nullable_to_non_nullable
          : codePrefix as String?,
      offerDays: offerDays == const $CopyWithPlaceholder()
          ? _value.offerDays
          // ignore: cast_nullable_to_non_nullable
          : offerDays as int?,
      audience: audience == const $CopyWithPlaceholder() || audience == null
          ? _value.audience
          // ignore: cast_nullable_to_non_nullable
          : audience as CampaignInputAudienceEnum,
      customerId: customerId == const $CopyWithPlaceholder()
          ? _value.customerId
          // ignore: cast_nullable_to_non_nullable
          : customerId as String?,
      serviceId: serviceId == const $CopyWithPlaceholder()
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String?,
      area: area == const $CopyWithPlaceholder()
          ? _value.area
          // ignore: cast_nullable_to_non_nullable
          : area as String?,
      idleDays: idleDays == const $CopyWithPlaceholder()
          ? _value.idleDays
          // ignore: cast_nullable_to_non_nullable
          : idleDays as int?,
      push: push == const $CopyWithPlaceholder()
          ? _value.push
          // ignore: cast_nullable_to_non_nullable
          : push as bool?,
      sendAt: sendAt == const $CopyWithPlaceholder()
          ? _value.sendAt
          // ignore: cast_nullable_to_non_nullable
          : sendAt as DateTime?,
    );
  }
}

extension $CampaignInputCopyWith on CampaignInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCampaignInput.copyWith(...)` or `instanceOfCampaignInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CampaignInputCWProxy get copyWith => _$CampaignInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CampaignInput _$CampaignInputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CampaignInput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['kind', 'title', 'body', 'audience']);
  final val = CampaignInput(
    kind: $checkedConvert('kind', (v) => $enumDecode(_$InboxKindEnumMap, v)),
    title: $checkedConvert('title', (v) => v as String),
    body: $checkedConvert('body', (v) => v as String),
    discountPercent: $checkedConvert(
      'discountPercent',
      (v) => (v as num?)?.toInt(),
    ),
    discountCapPaisa: $checkedConvert(
      'discountCapPaisa',
      (v) => (v as num?)?.toInt(),
    ),
    codePrefix: $checkedConvert('codePrefix', (v) => v as String?),
    offerDays: $checkedConvert('offerDays', (v) => (v as num?)?.toInt()),
    audience: $checkedConvert(
      'audience',
      (v) => $enumDecode(_$CampaignInputAudienceEnumEnumMap, v),
    ),
    customerId: $checkedConvert('customerId', (v) => v as String?),
    serviceId: $checkedConvert('serviceId', (v) => v as String?),
    area: $checkedConvert('area', (v) => v as String?),
    idleDays: $checkedConvert('idleDays', (v) => (v as num?)?.toInt()),
    push: $checkedConvert('push', (v) => v as bool? ?? false),
    sendAt: $checkedConvert(
      'sendAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$CampaignInputToJson(CampaignInput instance) =>
    <String, dynamic>{
      'kind': _$InboxKindEnumMap[instance.kind]!,
      'title': instance.title,
      'body': instance.body,
      'discountPercent': ?instance.discountPercent,
      'discountCapPaisa': ?instance.discountCapPaisa,
      'codePrefix': ?instance.codePrefix,
      'offerDays': ?instance.offerDays,
      'audience': _$CampaignInputAudienceEnumEnumMap[instance.audience]!,
      'customerId': ?instance.customerId,
      'serviceId': ?instance.serviceId,
      'area': ?instance.area,
      'idleDays': ?instance.idleDays,
      'push': ?instance.push,
      'sendAt': ?instance.sendAt?.toIso8601String(),
    };

const _$InboxKindEnumMap = {
  InboxKind.offer: 'offer',
  InboxKind.message: 'message',
};

const _$CampaignInputAudienceEnumEnumMap = {
  CampaignInputAudienceEnum.one: 'one',
  CampaignInputAudienceEnum.segment: 'segment',
  CampaignInputAudienceEnum.all: 'all',
};
