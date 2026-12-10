//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/campaign.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'campaign_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CampaignList {
  /// Returns a new [CampaignList] instance.
  CampaignList({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<Campaign> items;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CampaignList &&
            runtimeType == other.runtimeType &&
            equals([items], [other.items]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([items]);

  factory CampaignList.fromJson(Map<String, dynamic> json) =>
      _$CampaignListFromJson(json);

  Map<String, dynamic> toJson() => _$CampaignListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
