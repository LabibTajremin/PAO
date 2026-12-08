//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'shopping_receipt_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ShoppingReceiptInput {
  /// Returns a new [ShoppingReceiptInput] instance.
  ShoppingReceiptInput({required this.amountPaisa, required this.mediaIds});

  /// The receipt total; at most the budget.
  // minimum: 100
  @JsonKey(name: r'amountPaisa', required: true, includeIfNull: false)
  final int amountPaisa;

  @JsonKey(name: r'mediaIds', required: true, includeIfNull: false)
  final Set<String> mediaIds;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ShoppingReceiptInput &&
            runtimeType == other.runtimeType &&
            equals(
              [amountPaisa, mediaIds],
              [other.amountPaisa, other.mediaIds],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([amountPaisa, mediaIds]);

  factory ShoppingReceiptInput.fromJson(Map<String, dynamic> json) =>
      _$ShoppingReceiptInputFromJson(json);

  Map<String, dynamic> toJson() => _$ShoppingReceiptInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
