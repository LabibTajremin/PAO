//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'insights_areas_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InsightsAreasInner {
  /// Returns a new [InsightsAreasInner] instance.
  InsightsAreasInner({
    required this.area,

    required this.providers,

    required this.requests,

    required this.short,
  });

  @JsonKey(name: r'area', required: true, includeIfNull: false)
  final String area;

  /// Partners whose working area covers it; 0 when the map does not know the area.
  @JsonKey(name: r'providers', required: true, includeIfNull: false)
  final int providers;

  /// Requests over the last seven days.
  @JsonKey(name: r'requests', required: true, includeIfNull: false)
  final int requests;

  /// More than three weekly requests per covering partner.
  @JsonKey(name: r'short', required: true, includeIfNull: false)
  final bool short;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is InsightsAreasInner &&
            runtimeType == other.runtimeType &&
            equals(
              [area, providers, requests, short],
              [other.area, other.providers, other.requests, other.short],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([area, providers, requests, short]);

  factory InsightsAreasInner.fromJson(Map<String, dynamic> json) =>
      _$InsightsAreasInnerFromJson(json);

  Map<String, dynamic> toJson() => _$InsightsAreasInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
