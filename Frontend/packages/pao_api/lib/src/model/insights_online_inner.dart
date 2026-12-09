//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'insights_online_inner.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InsightsOnlineInner {
  /// Returns a new [InsightsOnlineInner] instance.
  InsightsOnlineInner({
    required this.providerId,

    required this.name,

    required this.seconds,

    required this.jobs,
  });

  @JsonKey(name: r'providerId', required: true, includeIfNull: false)
  final String providerId;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'seconds', required: true, includeIfNull: false)
  final int seconds;

  /// Jobs completed today.
  @JsonKey(name: r'jobs', required: true, includeIfNull: false)
  final int jobs;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is InsightsOnlineInner &&
            runtimeType == other.runtimeType &&
            equals(
              [providerId, name, seconds, jobs],
              [other.providerId, other.name, other.seconds, other.jobs],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([providerId, name, seconds, jobs]);

  factory InsightsOnlineInner.fromJson(Map<String, dynamic> json) =>
      _$InsightsOnlineInnerFromJson(json);

  Map<String, dynamic> toJson() => _$InsightsOnlineInnerToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
