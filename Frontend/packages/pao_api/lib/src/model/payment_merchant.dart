//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'payment_merchant.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PaymentMerchant {
  /// Returns a new [PaymentMerchant] instance.
  PaymentMerchant({required this.name, required this.phone});

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'phone', required: true, includeIfNull: false)
  final String phone;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PaymentMerchant &&
            runtimeType == other.runtimeType &&
            equals([name, phone], [other.name, other.phone]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([name, phone]);

  factory PaymentMerchant.fromJson(Map<String, dynamic> json) =>
      _$PaymentMerchantFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentMerchantToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
