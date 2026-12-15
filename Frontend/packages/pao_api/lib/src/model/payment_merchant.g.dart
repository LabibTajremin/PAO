// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_merchant.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PaymentMerchantCWProxy {
  PaymentMerchant name(String name);

  PaymentMerchant phone(String phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentMerchant(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentMerchant(...).copyWith(id: 12, name: "My name")
  /// ```
  PaymentMerchant call({String name, String phone});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPaymentMerchant.copyWith(...)` or call `instanceOfPaymentMerchant.copyWith.fieldName(value)` for a single field.
class _$PaymentMerchantCWProxyImpl implements _$PaymentMerchantCWProxy {
  const _$PaymentMerchantCWProxyImpl(this._value);

  final PaymentMerchant _value;

  @override
  PaymentMerchant name(String name) => call(name: name);

  @override
  PaymentMerchant phone(String phone) => call(phone: phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentMerchant(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentMerchant(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PaymentMerchant call({
    Object? name = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
  }) {
    return PaymentMerchant(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
    );
  }
}

extension $PaymentMerchantCopyWith on PaymentMerchant {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPaymentMerchant.copyWith(...)` or `instanceOfPaymentMerchant.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PaymentMerchantCWProxy get copyWith => _$PaymentMerchantCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentMerchant _$PaymentMerchantFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PaymentMerchant', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'phone']);
      final val = PaymentMerchant(
        name: $checkedConvert('name', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$PaymentMerchantToJson(PaymentMerchant instance) =>
    <String, dynamic>{'name': instance.name, 'phone': instance.phone};
