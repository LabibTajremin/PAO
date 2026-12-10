//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'call.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Call {
  /// Returns a new [Call] instance.
  Call({
    required this.id,

    required this.bookingId,

    required this.callerSide,

    required this.status,

    required this.startedAt,

    this.answeredAt,

    this.endedAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'bookingId', required: true, includeIfNull: false)
  final String bookingId;

  @JsonKey(name: r'callerSide', required: true, includeIfNull: false)
  final CallCallerSideEnum callerSide;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final CallStatusEnum status;

  @JsonKey(name: r'startedAt', required: true, includeIfNull: false)
  final DateTime startedAt;

  @JsonKey(name: r'answeredAt', required: false, includeIfNull: false)
  final DateTime? answeredAt;

  @JsonKey(name: r'endedAt', required: false, includeIfNull: false)
  final DateTime? endedAt;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Call &&
            runtimeType == other.runtimeType &&
            equals(
              [
                id,
                bookingId,
                callerSide,
                status,
                startedAt,
                answeredAt,
                endedAt,
              ],
              [
                other.id,
                other.bookingId,
                other.callerSide,
                other.status,
                other.startedAt,
                other.answeredAt,
                other.endedAt,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        id,
        bookingId,
        callerSide,
        status,
        startedAt,
        answeredAt,
        endedAt,
      ]);

  factory Call.fromJson(Map<String, dynamic> json) => _$CallFromJson(json);

  Map<String, dynamic> toJson() => _$CallToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum CallCallerSideEnum {
  @JsonValue(r'customer')
  customer(r'customer'),
  @JsonValue(r'provider')
  provider(r'provider');

  const CallCallerSideEnum(this.value);

  final String value;

  @override
  String toString() => value;
}

enum CallStatusEnum {
  @JsonValue(r'ringing')
  ringing(r'ringing'),
  @JsonValue(r'answered')
  answered(r'answered'),
  @JsonValue(r'ended')
  ended(r'ended'),
  @JsonValue(r'missed')
  missed(r'missed'),
  @JsonValue(r'declined')
  declined(r'declined');

  const CallStatusEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
