// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_list_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ShoppingListInputCWProxy {
  ShoppingListInput items(List<ShoppingItem> items);

  ShoppingListInput budgetPaisa(int budgetPaisa);

  ShoppingListInput listMediaId(String? listMediaId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ShoppingListInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ShoppingListInput(...).copyWith(id: 12, name: "My name")
  /// ```
  ShoppingListInput call({
    List<ShoppingItem> items,
    int budgetPaisa,
    String? listMediaId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfShoppingListInput.copyWith(...)` or call `instanceOfShoppingListInput.copyWith.fieldName(value)` for a single field.
class _$ShoppingListInputCWProxyImpl implements _$ShoppingListInputCWProxy {
  const _$ShoppingListInputCWProxyImpl(this._value);

  final ShoppingListInput _value;

  @override
  ShoppingListInput items(List<ShoppingItem> items) => call(items: items);

  @override
  ShoppingListInput budgetPaisa(int budgetPaisa) =>
      call(budgetPaisa: budgetPaisa);

  @override
  ShoppingListInput listMediaId(String? listMediaId) =>
      call(listMediaId: listMediaId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ShoppingListInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ShoppingListInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ShoppingListInput call({
    Object? items = const $CopyWithPlaceholder(),
    Object? budgetPaisa = const $CopyWithPlaceholder(),
    Object? listMediaId = const $CopyWithPlaceholder(),
  }) {
    return ShoppingListInput(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ShoppingItem>,
      budgetPaisa:
          budgetPaisa == const $CopyWithPlaceholder() || budgetPaisa == null
          ? _value.budgetPaisa
          // ignore: cast_nullable_to_non_nullable
          : budgetPaisa as int,
      listMediaId: listMediaId == const $CopyWithPlaceholder()
          ? _value.listMediaId
          // ignore: cast_nullable_to_non_nullable
          : listMediaId as String?,
    );
  }
}

extension $ShoppingListInputCopyWith on ShoppingListInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfShoppingListInput.copyWith(...)` or `instanceOfShoppingListInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ShoppingListInputCWProxy get copyWith =>
      _$ShoppingListInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShoppingListInput _$ShoppingListInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ShoppingListInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'budgetPaisa']);
      final val = ShoppingListInput(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ShoppingItem.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        budgetPaisa: $checkedConvert('budgetPaisa', (v) => (v as num).toInt()),
        listMediaId: $checkedConvert('listMediaId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$ShoppingListInputToJson(ShoppingListInput instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'budgetPaisa': instance.budgetPaisa,
      'listMediaId': ?instance.listMediaId,
    };
