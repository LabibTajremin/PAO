//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/admin_menu_photo.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'admin_menu_photo_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminMenuPhotoList {
  /// Returns a new [AdminMenuPhotoList] instance.
  AdminMenuPhotoList({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<AdminMenuPhoto> items;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AdminMenuPhotoList &&
            runtimeType == other.runtimeType &&
            equals([items], [other.items]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([items]);

  factory AdminMenuPhotoList.fromJson(Map<String, dynamic> json) =>
      _$AdminMenuPhotoListFromJson(json);

  Map<String, dynamic> toJson() => _$AdminMenuPhotoListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
