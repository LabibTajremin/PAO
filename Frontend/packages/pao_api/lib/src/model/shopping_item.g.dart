// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_item.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ShoppingItemCWProxy {
  ShoppingItem name(String name);

  ShoppingItem quantity(String quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ShoppingItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ShoppingItem(...).copyWith(id: 12, name: "My name")
  /// ```
  ShoppingItem call({String name, String quantity});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfShoppingItem.copyWith(...)` or call `instanceOfShoppingItem.copyWith.fieldName(value)` for a single field.
class _$ShoppingItemCWProxyImpl implements _$ShoppingItemCWProxy {
  const _$ShoppingItemCWProxyImpl(this._value);

  final ShoppingItem _value;

  @override
  ShoppingItem name(String name) => call(name: name);

  @override
  ShoppingItem quantity(String quantity) => call(quantity: quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ShoppingItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ShoppingItem(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ShoppingItem call({
    Object? name = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
  }) {
    return ShoppingItem(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      quantity: quantity == const $CopyWithPlaceholder() || quantity == null
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as String,
    );
  }
}

extension $ShoppingItemCopyWith on ShoppingItem {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfShoppingItem.copyWith(...)` or `instanceOfShoppingItem.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ShoppingItemCWProxy get copyWith => _$ShoppingItemCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShoppingItem _$ShoppingItemFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ShoppingItem', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'quantity']);
      final val = ShoppingItem(
        name: $checkedConvert('name', (v) => v as String),
        quantity: $checkedConvert('quantity', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ShoppingItemToJson(ShoppingItem instance) =>
    <String, dynamic>{'name': instance.name, 'quantity': instance.quantity};
