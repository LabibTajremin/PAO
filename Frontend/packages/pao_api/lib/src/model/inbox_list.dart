//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/inbox_message.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'inbox_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class InboxList {
  /// Returns a new [InboxList] instance.
  InboxList({required this.items, required this.unreadCount, this.nextCursor});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<InboxMessage> items;

  @JsonKey(name: r'unreadCount', required: true, includeIfNull: false)
  final int unreadCount;

  /// Opaque cursor for the next page (base64 of created_at and id).
  @JsonKey(name: r'nextCursor', required: false, includeIfNull: false)
  final String? nextCursor;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is InboxList &&
            runtimeType == other.runtimeType &&
            equals(
              [items, unreadCount, nextCursor],
              [other.items, other.unreadCount, other.nextCursor],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([items, unreadCount, nextCursor]);

  factory InboxList.fromJson(Map<String, dynamic> json) =>
      _$InboxListFromJson(json);

  Map<String, dynamic> toJson() => _$InboxListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
