//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/licence_requirement.dart';
import 'package:pao_api/src/model/service_schedule.dart';
import 'package:pao_api/src/model/localized_text.dart';
import 'package:pao_api/src/model/service_model.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'service_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ServiceInput {
  /// Returns a new [ServiceInput] instance.
  ServiceInput({
    required this.categoryId,

    required this.name,

    required this.iconKey,

    this.iconUrl,

    required this.serviceModel,

    required this.requiredLevel,

    required this.searchRadiusM,

    this.womenProvidersOnly,

    this.requiresLevel2,

    this.licenceRequirement,

    this.licenceTypeId,

    this.level2Checklist,

    this.published,

    this.schedule,
  });

  @JsonKey(name: r'categoryId', required: true, includeIfNull: false)
  final String categoryId;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final LocalizedText name;

  @JsonKey(name: r'iconKey', required: true, includeIfNull: false)
  final String iconKey;

  /// An iconUrl returned by the icon endpoints; absent uses iconKey.
  @JsonKey(name: r'iconUrl', required: false, includeIfNull: false)
  final String? iconUrl;

  @JsonKey(name: r'serviceModel', required: true, includeIfNull: false)
  final ServiceModel serviceModel;

  /// Verification level (PRD §6.1) — 0 Registered, 1 Verified, 2 PAO Verified Pro.
  // minimum: 0
  // maximum: 2
  @JsonKey(name: r'requiredLevel', required: true, includeIfNull: false)
  final int requiredLevel;

  // minimum: 500
  // maximum: 50000
  @JsonKey(name: r'searchRadiusM', required: true, includeIfNull: false)
  final int searchRadiusM;

  @JsonKey(name: r'womenProvidersOnly', required: false, includeIfNull: false)
  final bool? womenProvidersOnly;

  @JsonKey(name: r'requiresLevel2', required: false, includeIfNull: false)
  final bool? requiresLevel2;

  @JsonKey(name: r'licenceRequirement', required: false, includeIfNull: false)
  final LicenceRequirement? licenceRequirement;

  /// The licence type asked for; set unless licenceRequirement is off (ADR-0050).
  @JsonKey(name: r'licenceTypeId', required: false, includeIfNull: false)
  final String? licenceTypeId;

  @JsonKey(name: r'level2Checklist', required: false, includeIfNull: false)
  final List<LocalizedText>? level2Checklist;

  @JsonKey(name: r'published', required: false, includeIfNull: false)
  final bool? published;

  @JsonKey(name: r'schedule', required: false, includeIfNull: false)
  final ServiceSchedule? schedule;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ServiceInput &&
            runtimeType == other.runtimeType &&
            equals(
              [
                categoryId,
                name,
                iconKey,
                iconUrl,
                serviceModel,
                requiredLevel,
                searchRadiusM,
                womenProvidersOnly,
                requiresLevel2,
                licenceRequirement,
                licenceTypeId,
                level2Checklist,
                published,
                schedule,
              ],
              [
                other.categoryId,
                other.name,
                other.iconKey,
                other.iconUrl,
                other.serviceModel,
                other.requiredLevel,
                other.searchRadiusM,
                other.womenProvidersOnly,
                other.requiresLevel2,
                other.licenceRequirement,
                other.licenceTypeId,
                other.level2Checklist,
                other.published,
                other.schedule,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        categoryId,
        name,
        iconKey,
        iconUrl,
        serviceModel,
        requiredLevel,
        searchRadiusM,
        womenProvidersOnly,
        requiresLevel2,
        licenceRequirement,
        licenceTypeId,
        level2Checklist,
        published,
        schedule,
      ]);

  factory ServiceInput.fromJson(Map<String, dynamic> json) =>
      _$ServiceInputFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
