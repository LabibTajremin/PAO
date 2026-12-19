//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/campaign_input.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'campaign.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Campaign {
  /// Returns a new [Campaign] instance.
  Campaign({
    required this.id,

    required this.input,

    required this.status,

    required this.recipients,

    required this.createdAt,

    this.sentAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'input', required: true, includeIfNull: false)
  final CampaignInput input;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final CampaignStatusEnum status;

  @JsonKey(name: r'recipients', required: true, includeIfNull: false)
  final int recipients;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'sentAt', required: false, includeIfNull: false)
  final DateTime? sentAt;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Campaign &&
            runtimeType == other.runtimeType &&
            equals(
              [id, input, status, recipients, createdAt, sentAt],
              [
                other.id,
                other.input,
                other.status,
                other.recipients,
                other.createdAt,
                other.sentAt,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([id, input, status, recipients, createdAt, sentAt]);

  factory Campaign.fromJson(Map<String, dynamic> json) =>
      _$CampaignFromJson(json);

  Map<String, dynamic> toJson() => _$CampaignToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CampaignStatusEnum {
  @JsonValue(r'draft')
  draft(r'draft'),
  @JsonValue(r'scheduled')
  scheduled(r'scheduled'),
  @JsonValue(r'sent')
  sent(r'sent');

  const CampaignStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
