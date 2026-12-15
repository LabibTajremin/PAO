// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_sections.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PaymentSectionsCWProxy {
  PaymentSections items(List<PaymentSection> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentSections(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentSections(...).copyWith(id: 12, name: "My name")
  /// ```
  PaymentSections call({List<PaymentSection> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPaymentSections.copyWith(...)` or call `instanceOfPaymentSections.copyWith.fieldName(value)` for a single field.
class _$PaymentSectionsCWProxyImpl implements _$PaymentSectionsCWProxy {
  const _$PaymentSectionsCWProxyImpl(this._value);

  final PaymentSections _value;

  @override
  PaymentSections items(List<PaymentSection> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PaymentSections(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PaymentSections(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PaymentSections call({Object? items = const $CopyWithPlaceholder()}) {
    return PaymentSections(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<PaymentSection>,
    );
  }
}

extension $PaymentSectionsCopyWith on PaymentSections {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPaymentSections.copyWith(...)` or `instanceOfPaymentSections.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PaymentSectionsCWProxy get copyWith => _$PaymentSectionsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentSections _$PaymentSectionsFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PaymentSections', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = PaymentSections(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => PaymentSection.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PaymentSectionsToJson(PaymentSections instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
