//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/insights_today.dart';
import 'package:pao_api/src/model/insights_areas_inner.dart';
import 'package:pao_api/src/model/insights_services_inner.dart';
import 'package:pao_api/src/model/insights_online_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'insights.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Insights {
  /// Returns a new [Insights] instance.
  Insights({
    required this.today,

    required this.busyHours,

    required this.services,

    required this.areas,

    required this.online,

    required this.generatedAt,
  });

  @JsonKey(name: r'today', required: true, includeIfNull: false)
  final InsightsToday today;

  /// Requests per Dhaka hour 0–23 over the last seven days.
  @JsonKey(name: r'busyHours', required: true, includeIfNull: false)
  final List<int> busyHours;

  @JsonKey(name: r'services', required: true, includeIfNull: false)
  final List<InsightsServicesInner> services;

  /// The busiest areas this week, most requests first.
  @JsonKey(name: r'areas', required: true, includeIfNull: false)
  final List<InsightsAreasInner> areas;

  /// The partners online longest today.
  @JsonKey(name: r'online', required: true, includeIfNull: false)
  final List<InsightsOnlineInner> online;

  @JsonKey(name: r'generatedAt', required: true, includeIfNull: false)
  final DateTime generatedAt;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Insights &&
            runtimeType == other.runtimeType &&
            equals(
              [today, busyHours, services, areas, online, generatedAt],
              [
                other.today,
                other.busyHours,
                other.services,
                other.areas,
                other.online,
                other.generatedAt,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        today,
        busyHours,
        services,
        areas,
        online,
        generatedAt,
      ]);

  factory Insights.fromJson(Map<String, dynamic> json) =>
      _$InsightsFromJson(json);

  Map<String, dynamic> toJson() => _$InsightsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
