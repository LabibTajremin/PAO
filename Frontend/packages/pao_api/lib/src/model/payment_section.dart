//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/localized_text.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'payment_section.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PaymentSection {
  /// Returns a new [PaymentSection] instance.
  PaymentSection({
    required this.serviceId,

    required this.serviceName,

    required this.payments,

    required this.amount,

    required this.pending,
  });

  @JsonKey(name: r'serviceId', required: true, includeIfNull: false)
  final String serviceId;

  @JsonKey(name: r'serviceName', required: true, includeIfNull: false)
  final LocalizedText serviceName;

  /// Payments with a part for the service.
  @JsonKey(name: r'payments', required: true, includeIfNull: false)
  final int payments;

  /// Amount in paisa (1 BDT = 100 paisa). Never a float (04-decisions.md E9).
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  /// Parts waiting for review.
  @JsonKey(name: r'pending', required: true, includeIfNull: false)
  final int pending;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PaymentSection &&
            runtimeType == other.runtimeType &&
            equals(
              [serviceId, serviceName, payments, amount, pending],
              [
                other.serviceId,
                other.serviceName,
                other.payments,
                other.amount,
                other.pending,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([serviceId, serviceName, payments, amount, pending]);

  factory PaymentSection.fromJson(Map<String, dynamic> json) =>
      _$PaymentSectionFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentSectionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
