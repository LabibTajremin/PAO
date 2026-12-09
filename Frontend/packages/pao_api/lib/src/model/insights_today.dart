//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'insights_today.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InsightsToday {
  /// Returns a new [InsightsToday] instance.
  InsightsToday({
    required this.requested,

    required this.completed,

    required this.missed,

    required this.onlineNow,

    required this.averageOnlineSeconds,
  });

  /// Requests made today (Dhaka).
  @JsonKey(name: r'requested', required: true, includeIfNull: false)
  final int requested;

  /// Jobs completed today.
  @JsonKey(name: r'completed', required: true, includeIfNull: false)
  final int completed;

  /// Requests today no partner took (declined or timed out).
  @JsonKey(name: r'missed', required: true, includeIfNull: false)
  final int missed;

  /// Verified partners online now.
  @JsonKey(name: r'onlineNow', required: true, includeIfNull: false)
  final int onlineNow;

  /// Average time online today among partners who went online.
  @JsonKey(name: r'averageOnlineSeconds', required: true, includeIfNull: false)
  final int averageOnlineSeconds;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is InsightsToday &&
            runtimeType == other.runtimeType &&
            equals(
              [requested, completed, missed, onlineNow, averageOnlineSeconds],
              [
                other.requested,
                other.completed,
                other.missed,
                other.onlineNow,
                other.averageOnlineSeconds,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        requested,
        completed,
        missed,
        onlineNow,
        averageOnlineSeconds,
      ]);

  factory InsightsToday.fromJson(Map<String, dynamic> json) =>
      _$InsightsTodayFromJson(json);

  Map<String, dynamic> toJson() => _$InsightsTodayToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
