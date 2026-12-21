//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'campaign_sample.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CampaignSample {
  /// Returns a new [CampaignSample] instance.
  CampaignSample({
    required this.name,

    required this.title,

    required this.body,

    this.code,

    this.expiresAt,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'title', required: true, includeIfNull: false)
  final String title;

  @JsonKey(name: r'body', required: true, includeIfNull: false)
  final String body;

  /// A code like the customer's own; offers only.
  @JsonKey(name: r'code', required: false, includeIfNull: false)
  final String? code;

  @JsonKey(name: r'expiresAt', required: false, includeIfNull: false)
  final DateTime? expiresAt;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CampaignSample &&
            runtimeType == other.runtimeType &&
            equals(
              [name, title, body, code, expiresAt],
              [
                other.name,
                other.title,
                other.body,
                other.code,
                other.expiresAt,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([name, title, body, code, expiresAt]);

  factory CampaignSample.fromJson(Map<String, dynamic> json) =>
      _$CampaignSampleFromJson(json);

  Map<String, dynamic> toJson() => _$CampaignSampleToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
