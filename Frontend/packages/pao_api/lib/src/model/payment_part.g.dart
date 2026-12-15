// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_part.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PaymentPartCWProxy {
  PaymentPart serviceId(String serviceId);

  PaymentPart serviceName(LocalizedText serviceName);

  PaymentPart amount(int amount);

  PaymentPart status(PaymentSubmissionStatus status);

  PaymentPart reviewedAt(DateTime? reviewedAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentPart(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentPart(...).copyWith(id: 12, name: "My name")
  /// ```
  PaymentPart call({
    String serviceId,
    LocalizedText serviceName,
    int amount,
    PaymentSubmissionStatus status,
    DateTime? reviewedAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPaymentPart.copyWith(...)` or call `instanceOfPaymentPart.copyWith.fieldName(value)` for a single field.
class _$PaymentPartCWProxyImpl implements _$PaymentPartCWProxy {
  const _$PaymentPartCWProxyImpl(this._value);

  final PaymentPart _value;

  @override
  PaymentPart serviceId(String serviceId) => call(serviceId: serviceId);

  @override
  PaymentPart serviceName(LocalizedText serviceName) =>
      call(serviceName: serviceName);

  @override
  PaymentPart amount(int amount) => call(amount: amount);

  @override
  PaymentPart status(PaymentSubmissionStatus status) => call(status: status);

  @override
  PaymentPart reviewedAt(DateTime? reviewedAt) => call(reviewedAt: reviewedAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentPart(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentPart(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PaymentPart call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? reviewedAt = const $CopyWithPlaceholder(),
  }) {
    return PaymentPart(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      serviceName:
          serviceName == const $CopyWithPlaceholder() || serviceName == null
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as LocalizedText,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as PaymentSubmissionStatus,
      reviewedAt: reviewedAt == const $CopyWithPlaceholder()
          ? _value.reviewedAt
          // ignore: cast_nullable_to_non_nullable
          : reviewedAt as DateTime?,
    );
  }
}

extension $PaymentPartCopyWith on PaymentPart {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPaymentPart.copyWith(...)` or `instanceOfPaymentPart.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PaymentPartCWProxy get copyWith => _$PaymentPartCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentPart _$PaymentPartFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PaymentPart', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['serviceId', 'serviceName', 'amount', 'status'],
      );
      final val = PaymentPart(
        serviceId: $checkedConvert('serviceId', (v) => v as String),
        serviceName: $checkedConvert(
          'serviceName',
          (v) => LocalizedText.fromJson(v as Map<String, dynamic>),
        ),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$PaymentSubmissionStatusEnumMap, v),
        ),
        reviewedAt: $checkedConvert(
          'reviewedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PaymentPartToJson(PaymentPart instance) =>
    <String, dynamic>{
      'serviceId': instance.serviceId,
      'serviceName': instance.serviceName.toJson(),
      'amount': instance.amount,
      'status': _$PaymentSubmissionStatusEnumMap[instance.status]!,
      'reviewedAt': ?instance.reviewedAt?.toIso8601String(),
    };

const _$PaymentSubmissionStatusEnumMap = {
  PaymentSubmissionStatus.pending: 'pending',
  PaymentSubmissionStatus.confirmed: 'confirmed',
  PaymentSubmissionStatus.rejected: 'rejected',
};
