//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/booking_create.dart';
import 'package:pao_api/src/model/shopping_list_input.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'bazar_order_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BazarOrderInput {
  /// Returns a new [BazarOrderInput] instance.
  BazarOrderInput({required this.booking, required this.list});

  @JsonKey(name: r'booking', required: true, includeIfNull: false)
  final BookingCreate booking;

  @JsonKey(name: r'list', required: true, includeIfNull: false)
  final ShoppingListInput list;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BazarOrderInput &&
            runtimeType == other.runtimeType &&
            equals([booking, list], [other.booking, other.list]);
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^ mapPropsToHashCode([booking, list]);

  factory BazarOrderInput.fromJson(Map<String, dynamic> json) =>
      _$BazarOrderInputFromJson(json);

  Map<String, dynamic> toJson() => _$BazarOrderInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
