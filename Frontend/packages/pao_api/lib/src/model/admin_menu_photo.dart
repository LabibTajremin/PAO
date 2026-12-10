//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/menu_photo_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'admin_menu_photo.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminMenuPhoto {
  /// Returns a new [AdminMenuPhoto] instance.
  AdminMenuPhoto({
    required this.id,

    required this.providerId,

    required this.providerName,

    required this.status,

    required this.url,

    this.rejectionReason,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'providerId', required: true, includeIfNull: false)
  final String providerId;

  @JsonKey(name: r'providerName', required: true, includeIfNull: false)
  final String providerName;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final MenuPhotoStatus status;

  @JsonKey(name: r'url', required: true, includeIfNull: false)
  final String url;

  @JsonKey(name: r'rejectionReason', required: false, includeIfNull: false)
  final String? rejectionReason;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AdminMenuPhoto &&
            runtimeType == other.runtimeType &&
            equals(
              [
                id,
                providerId,
                providerName,
                status,
                url,
                rejectionReason,
                createdAt,
              ],
              [
                other.id,
                other.providerId,
                other.providerName,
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
      mapPropsToHashCode([
        id,
        providerId,
        providerName,
        status,
        url,
        rejectionReason,
        createdAt,
      ]);

  factory AdminMenuPhoto.fromJson(Map<String, dynamic> json) =>
      _$AdminMenuPhotoFromJson(json);

  Map<String, dynamic> toJson() => _$AdminMenuPhotoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
