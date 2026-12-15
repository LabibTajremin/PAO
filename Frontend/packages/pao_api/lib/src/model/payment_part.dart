//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/payment_submission_status.dart';
import 'package:pao_api/src/model/localized_text.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'payment_part.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PaymentPart {
  /// Returns a new [PaymentPart] instance.
  PaymentPart({
    required this.serviceId,

    required this.serviceName,

    required this.amount,

    required this.status,

    this.reviewedAt,
  });

  @JsonKey(name: r'serviceId', required: true, includeIfNull: false)
  final String serviceId;

  @JsonKey(name: r'serviceName', required: true, includeIfNull: false)
  final LocalizedText serviceName;

  /// Amount in paisa (1 BDT = 100 paisa). Never a float (04-decisions.md E9).
  @JsonKey(name: r'amount', required: true, includeIfNull: false)
  final int amount;

  @JsonKey(name: r'status', required: true, includeIfNull: false)
  final PaymentSubmissionStatus status;

  @JsonKey(name: r'reviewedAt', required: false, includeIfNull: false)
  final DateTime? reviewedAt;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PaymentPart &&
            runtimeType == other.runtimeType &&
            equals(
              [serviceId, serviceName, amount, status, reviewedAt],
              [
                other.serviceId,
                other.serviceName,
                other.amount,
                other.status,
                other.reviewedAt,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([serviceId, serviceName, amount, status, reviewedAt]);

  factory PaymentPart.fromJson(Map<String, dynamic> json) =>
      _$PaymentPartFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentPartToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
