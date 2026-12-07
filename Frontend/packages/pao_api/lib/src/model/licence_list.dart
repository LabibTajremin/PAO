//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/licence.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'licence_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LicenceList {
  /// Returns a new [LicenceList] instance.
  LicenceList({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<Licence> items;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is LicenceList &&
            runtimeType == other.runtimeType &&
            equals([items], [other.items]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([items]);

  factory LicenceList.fromJson(Map<String, dynamic> json) =>
      _$LicenceListFromJson(json);

  Map<String, dynamic> toJson() => _$LicenceListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
