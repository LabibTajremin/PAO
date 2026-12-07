//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/licence_type.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'licence_type_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LicenceTypeList {
  /// Returns a new [LicenceTypeList] instance.
  LicenceTypeList({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<LicenceType> items;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LicenceTypeList &&
            runtimeType == other.runtimeType &&
            equals([items], [other.items]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([items]);

  factory LicenceTypeList.fromJson(Map<String, dynamic> json) =>
      _$LicenceTypeListFromJson(json);

  Map<String, dynamic> toJson() => _$LicenceTypeListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
