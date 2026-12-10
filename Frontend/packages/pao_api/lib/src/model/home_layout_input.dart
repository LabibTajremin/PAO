//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/home_layout_item.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'home_layout_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HomeLayoutInput {
  /// Returns a new [HomeLayoutInput] instance.
  HomeLayoutInput({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<HomeLayoutItem> items;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HomeLayoutInput &&
            runtimeType == other.runtimeType &&
            equals([items], [other.items]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([items]);

  factory HomeLayoutInput.fromJson(Map<String, dynamic> json) =>
      _$HomeLayoutInputFromJson(json);

  Map<String, dynamic> toJson() => _$HomeLayoutInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
