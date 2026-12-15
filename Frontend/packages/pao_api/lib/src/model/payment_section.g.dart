// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_section.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PaymentSectionCWProxy {
  PaymentSection serviceId(String serviceId);

  PaymentSection serviceName(LocalizedText serviceName);

  PaymentSection payments(int payments);

  PaymentSection amount(int amount);

  PaymentSection pending(int pending);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentSection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentSection(...).copyWith(id: 12, name: "My name")
  /// ```
  PaymentSection call({
    String serviceId,
    LocalizedText serviceName,
    int payments,
    int amount,
    int pending,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPaymentSection.copyWith(...)` or call `instanceOfPaymentSection.copyWith.fieldName(value)` for a single field.
class _$PaymentSectionCWProxyImpl implements _$PaymentSectionCWProxy {
  const _$PaymentSectionCWProxyImpl(this._value);

  final PaymentSection _value;

  @override
  PaymentSection serviceId(String serviceId) => call(serviceId: serviceId);

  @override
  PaymentSection serviceName(LocalizedText serviceName) =>
      call(serviceName: serviceName);

  @override
  PaymentSection payments(int payments) => call(payments: payments);

  @override
  PaymentSection amount(int amount) => call(amount: amount);

  @override
  PaymentSection pending(int pending) => call(pending: pending);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentSection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentSection(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PaymentSection call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? payments = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? pending = const $CopyWithPlaceholder(),
  }) {
    return PaymentSection(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      serviceName:
          serviceName == const $CopyWithPlaceholder() || serviceName == null
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as LocalizedText,
      payments: payments == const $CopyWithPlaceholder() || payments == null
          ? _value.payments
          // ignore: cast_nullable_to_non_nullable
          : payments as int,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as int,
      pending: pending == const $CopyWithPlaceholder() || pending == null
          ? _value.pending
          // ignore: cast_nullable_to_non_nullable
          : pending as int,
    );
  }
}

extension $PaymentSectionCopyWith on PaymentSection {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPaymentSection.copyWith(...)` or `instanceOfPaymentSection.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PaymentSectionCWProxy get copyWith => _$PaymentSectionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentSection _$PaymentSectionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PaymentSection', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'serviceId',
          'serviceName',
          'payments',
          'amount',
          'pending',
        ],
      );
      final val = PaymentSection(
        serviceId: $checkedConvert('serviceId', (v) => v as String),
        serviceName: $checkedConvert(
          'serviceName',
          (v) => LocalizedText.fromJson(v as Map<String, dynamic>),
        ),
        payments: $checkedConvert('payments', (v) => (v as num).toInt()),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        pending: $checkedConvert('pending', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$PaymentSectionToJson(PaymentSection instance) =>
    <String, dynamic>{
      'serviceId': instance.serviceId,
      'serviceName': instance.serviceName.toJson(),
      'payments': instance.payments,
      'amount': instance.amount,
      'pending': instance.pending,
    };
