//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/menu_photo_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'menu_photo.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MenuPhoto {
  /// Returns a new [MenuPhoto] instance.
  MenuPhoto({
    required this.id,

    required this.status,

    required this.url,

    this.rejectionReason,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final MenuPhotoStatus status;

  /// A 5-minute link.
  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(name: r'rejectionReason', required: false, includeIfNull: false)
  final String? rejectionReason;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MenuPhoto &&
            runtimeType == other.runtimeType &&
            equals(
              [id, status, url, rejectionReason, createdAt],
              [
                other.id,
                other.status,
                other.url,
                other.rejectionReason,
                other.createdAt,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([id, status, url, rejectionReason, createdAt]);

  factory MenuPhoto.fromJson(Map<String, dynamic> json) =>
      _$MenuPhotoFromJson(json);

  Map<String, dynamic> toJson() => _$MenuPhotoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
