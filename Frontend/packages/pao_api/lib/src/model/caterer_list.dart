//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/caterer_card.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'caterer_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CatererList {
  /// Returns a new [CatererList] instance.
  CatererList({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<CatererCard> items;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CatererList &&
            runtimeType == other.runtimeType &&
            equals([items], [other.items]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([items]);

  factory CatererList.fromJson(Map<String, dynamic> json) =>
      _$CatererListFromJson(json);

  Map<String, dynamic> toJson() => _$CatererListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
