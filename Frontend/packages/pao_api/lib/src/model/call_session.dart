//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/call.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'call_session.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CallSession {
  /// Returns a new [CallSession] instance.
  CallSession({required this.details, required this.url, required this.token});

  @JsonKey(name: r'details', required: true, includeIfNull: false)
  final Call details;

  /// The LiveKit server address (wss://).
  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  /// A LiveKit access token for this call's room only.
  @JsonKey(name: r'token', required: true, includeIfNull: false)
  final String token;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CallSession &&
            runtimeType == other.runtimeType &&
            equals(
              [details, url, token],
              [other.details, other.url, other.token],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([details, url, token]);

  factory CallSession.fromJson(Map<String, dynamic> json) =>
      _$CallSessionFromJson(json);

  Map<String, dynamic> toJson() => _$CallSessionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
