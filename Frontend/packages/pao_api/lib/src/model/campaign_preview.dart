//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/campaign_sample.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'campaign_preview.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CampaignPreview {
  /// Returns a new [CampaignPreview] instance.
  CampaignPreview({required this.matches, this.sample});

  /// Customers the audience selects now.
  @JsonKey(name: r'matches', required: true, includeIfNull: false)
  final int matches;

  @JsonKey(name: r'sample', required: false, includeIfNull: false)
  final CampaignSample? sample;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CampaignPreview &&
            runtimeType == other.runtimeType &&
            equals([matches, sample], [other.matches, other.sample]);
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([matches, sample]);

  factory CampaignPreview.fromJson(Map<String, dynamic> json) =>
      _$CampaignPreviewFromJson(json);

  Map<String, dynamic> toJson() => _$CampaignPreviewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
