//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/shopping_item.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'shopping_list_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ShoppingListInput {
  /// Returns a new [ShoppingListInput] instance.
  ShoppingListInput({
    required this.items,

    required this.budgetPaisa,

    this.listMediaId,
  });

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ShoppingItem> items;

  /// The most the shopper may spend, in paisa.
  // minimum: 10000
  // maximum: 5000000
  @JsonKey(name: r'budgetPaisa', required: true, includeIfNull: false)
  final int budgetPaisa;

  /// A photo of a handwritten list (purpose bazar_list).
  @JsonKey(name: r'listMediaId', required: false, includeIfNull: false)
  final String? listMediaId;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ShoppingListInput &&
            runtimeType == other.runtimeType &&
            equals(
              [items, budgetPaisa, listMediaId],
              [other.items, other.budgetPaisa, other.listMediaId],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([items, budgetPaisa, listMediaId]);

  factory ShoppingListInput.fromJson(Map<String, dynamic> json) =>
      _$ShoppingListInputFromJson(json);

  Map<String, dynamic> toJson() => _$ShoppingListInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
