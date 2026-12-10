//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'shopping_item.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ShoppingItem {
  /// Returns a new [ShoppingItem] instance.
  ShoppingItem({required this.name, required this.quantity});

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'quantity', required: true, includeIfNull: false)
  final String quantity;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ShoppingItem &&
            runtimeType == other.runtimeType &&
            equals([name, quantity], [other.name, other.quantity]);
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([name, quantity]);

  factory ShoppingItem.fromJson(Map<String, dynamic> json) =>
      _$ShoppingItemFromJson(json);

  Map<String, dynamic> toJson() => _$ShoppingItemToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
