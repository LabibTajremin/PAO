//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/shopping_item.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'shopping_list.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ShoppingList {
  /// Returns a new [ShoppingList] instance.
  ShoppingList({
    required this.bookingId,

    required this.items,

    required this.budgetPaisa,

    this.listPhotoUrl,

    this.receiptPaisa,

    required this.receiptPhotoUrls,
  });

  @JsonKey(name: r'bookingId', required: true, includeIfNull: false)
  final String bookingId;

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<ShoppingItem> items;

  /// Amount in paisa (1 BDT = 100 paisa). Never a float (04-decisions.md E9).
  @JsonKey(name: r'budgetPaisa', required: true, includeIfNull: false)
  final int budgetPaisa;

  /// A 5-minute link to the handwritten list.
  @JsonKey(name: r'listPhotoUrl', required: false, includeIfNull: false)
  final String? listPhotoUrl;

  /// Amount in paisa (1 BDT = 100 paisa). Never a float (04-decisions.md E9).
  @JsonKey(name: r'receiptPaisa', required: false, includeIfNull: false)
  final int? receiptPaisa;

  @JsonKey(name: r'receiptPhotoUrls', required: true, includeIfNull: false)
  final List<String> receiptPhotoUrls;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ShoppingList &&
            runtimeType == other.runtimeType &&
            equals(
              [
                bookingId,
                items,
                budgetPaisa,
                listPhotoUrl,
                receiptPaisa,
                receiptPhotoUrls,
              ],
              [
                other.bookingId,
                other.items,
                other.budgetPaisa,
                other.listPhotoUrl,
                other.receiptPaisa,
                other.receiptPhotoUrls,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        bookingId,
        items,
        budgetPaisa,
        listPhotoUrl,
        receiptPaisa,
        receiptPhotoUrls,
      ]);

  factory ShoppingList.fromJson(Map<String, dynamic> json) =>
      _$ShoppingListFromJson(json);

  Map<String, dynamic> toJson() => _$ShoppingListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
