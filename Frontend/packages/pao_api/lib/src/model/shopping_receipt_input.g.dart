// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_receipt_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ShoppingReceiptInputCWProxy {
  ShoppingReceiptInput amountPaisa(int amountPaisa);

  ShoppingReceiptInput mediaIds(Set<String> mediaIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ShoppingReceiptInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ShoppingReceiptInput(...).copyWith(id: 12, name: "My name")
  /// ```
  ShoppingReceiptInput call({int amountPaisa, Set<String> mediaIds});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfShoppingReceiptInput.copyWith(...)` or call `instanceOfShoppingReceiptInput.copyWith.fieldName(value)` for a single field.
class _$ShoppingReceiptInputCWProxyImpl
    implements _$ShoppingReceiptInputCWProxy {
  const _$ShoppingReceiptInputCWProxyImpl(this._value);

  final ShoppingReceiptInput _value;

  @override
  ShoppingReceiptInput amountPaisa(int amountPaisa) =>
      call(amountPaisa: amountPaisa);

  @override
  ShoppingReceiptInput mediaIds(Set<String> mediaIds) =>
      call(mediaIds: mediaIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ShoppingReceiptInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ShoppingReceiptInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ShoppingReceiptInput call({
    Object? amountPaisa = const $CopyWithPlaceholder(),
    Object? mediaIds = const $CopyWithPlaceholder(),
  }) {
    return ShoppingReceiptInput(
      amountPaisa:
          amountPaisa == const $CopyWithPlaceholder() || amountPaisa == null
          ? _value.amountPaisa
          // ignore: cast_nullable_to_non_nullable
          : amountPaisa as int,
      mediaIds: mediaIds == const $CopyWithPlaceholder() || mediaIds == null
          ? _value.mediaIds
          // ignore: cast_nullable_to_non_nullable
          : mediaIds as Set<String>,
    );
  }
}

extension $ShoppingReceiptInputCopyWith on ShoppingReceiptInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfShoppingReceiptInput.copyWith(...)` or `instanceOfShoppingReceiptInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ShoppingReceiptInputCWProxy get copyWith =>
      _$ShoppingReceiptInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShoppingReceiptInput _$ShoppingReceiptInputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ShoppingReceiptInput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['amountPaisa', 'mediaIds']);
  final val = ShoppingReceiptInput(
    amountPaisa: $checkedConvert('amountPaisa', (v) => (v as num).toInt()),
    mediaIds: $checkedConvert(
      'mediaIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toSet(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ShoppingReceiptInputToJson(
  ShoppingReceiptInput instance,
) => <String, dynamic>{
  'amountPaisa': instance.amountPaisa,
  'mediaIds': instance.mediaIds.toList(),
};
