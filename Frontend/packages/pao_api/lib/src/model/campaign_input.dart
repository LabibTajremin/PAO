//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/inbox_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'campaign_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CampaignInput {
  /// Returns a new [CampaignInput] instance.
  CampaignInput({
    required this.kind,

    required this.title,

    required this.body,

    this.discountPercent,

    this.discountCapPaisa,

    this.codePrefix,

    this.offerDays,

    required this.audience,

    this.customerId,

    this.serviceId,

    this.areas,

    this.idleDays,

    this.push = false,

    this.sendAt,

    this.draft = false,
  });

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final InboxKind kind;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final String body;

  /// Offers only; required for them.
  // minimum: 1
  // maximum: 90
  @JsonKey(name: r'discountPercent', required: false, includeIfNull: false)
  final int? discountPercent;

  // minimum: 1
  @JsonKey(name: r'discountCapPaisa', required: false, includeIfNull: false)
  final int? discountCapPaisa;

  /// Offers only; PAO when absent.
  @JsonKey(name: r'codePrefix', required: false, includeIfNull: false)
  final String? codePrefix;

  /// Offers only; 14 when absent.
  // minimum: 1
  // maximum: 365
  @JsonKey(name: r'offerDays', required: false, includeIfNull: false)
  final int? offerDays;

  @JsonKey(name: r'audience', required: true, includeIfNull: false)
  final CampaignInputAudienceEnum audience;

  /// The customer, for `one`.
  @JsonKey(name: r'customerId', required: false, includeIfNull: false)
  final String? customerId;

  /// Segment: booked this service.
  @JsonKey(name: r'serviceId', required: false, includeIfNull: false)
  final String? serviceId;

  /// Segment: booked in an area containing any of these texts.
  @JsonKey(name: r'areas', required: false, includeIfNull: false)
  final List<String>? areas;

  /// Segment: last booking at least this many days ago.
  // minimum: 1
  // maximum: 3650
  @JsonKey(name: r'idleDays', required: false, includeIfNull: false)
  final int? idleDays;

  @JsonKey(
    defaultValue: false,
    name: r'push',
    required: false,
    includeIfNull: false,
  )
  final bool? push;

  /// Absent sends at once.
  @JsonKey(name: r'sendAt', required: false, includeIfNull: false)
  final DateTime? sendAt;

  /// Keep it unsent until saved without this.
  @JsonKey(
    defaultValue: false,
    name: r'draft',
    required: false,
    includeIfNull: false,
  )
  final bool? draft;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CampaignInput &&
            runtimeType == other.runtimeType &&
            equals(
              [
                kind,
                title,
                body,
                discountPercent,
                discountCapPaisa,
                codePrefix,
                offerDays,
                audience,
                customerId,
                serviceId,
                areas,
                idleDays,
                push,
                sendAt,
                draft,
              ],
              [
                other.kind,
                other.title,
                other.body,
                other.discountPercent,
                other.discountCapPaisa,
                other.codePrefix,
                other.offerDays,
                other.audience,
                other.customerId,
                other.serviceId,
                other.areas,
                other.idleDays,
                other.push,
                other.sendAt,
                other.draft,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        kind,
        title,
        body,
        discountPercent,
        discountCapPaisa,
        codePrefix,
        offerDays,
        audience,
        customerId,
        serviceId,
        areas,
        idleDays,
        push,
        sendAt,
        draft,
      ]);

  factory CampaignInput.fromJson(Map<String, dynamic> json) =>
      _$CampaignInputFromJson(json);

  Map<String, dynamic> toJson() => _$CampaignInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CampaignInputAudienceEnum {
  @JsonValue(r'one')
  one(r'one'),
  @JsonValue(r'segment')
  segment(r'segment'),
  @JsonValue(r'all')
  all(r'all');

  const CampaignInputAudienceEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
