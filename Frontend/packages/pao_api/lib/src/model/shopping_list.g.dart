// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ShoppingListCWProxy {
  ShoppingList bookingId(String bookingId);

  ShoppingList items(List<ShoppingItem> items);

  ShoppingList budgetPaisa(int budgetPaisa);

  ShoppingList listPhotoUrl(String? listPhotoUrl);

  ShoppingList receiptPaisa(int? receiptPaisa);

  ShoppingList receiptPhotoUrls(List<String> receiptPhotoUrls);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ShoppingList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ShoppingList(...).copyWith(id: 12, name: "My name")
  /// ```
  ShoppingList call({
    String bookingId,
    List<ShoppingItem> items,
    int budgetPaisa,
    String? listPhotoUrl,
    int? receiptPaisa,
    List<String> receiptPhotoUrls,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfShoppingList.copyWith(...)` or call `instanceOfShoppingList.copyWith.fieldName(value)` for a single field.
class _$ShoppingListCWProxyImpl implements _$ShoppingListCWProxy {
  const _$ShoppingListCWProxyImpl(this._value);

  final ShoppingList _value;

  @override
  ShoppingList bookingId(String bookingId) => call(bookingId: bookingId);

  @override
  ShoppingList items(List<ShoppingItem> items) => call(items: items);

  @override
  ShoppingList budgetPaisa(int budgetPaisa) => call(budgetPaisa: budgetPaisa);

  @override
  ShoppingList listPhotoUrl(String? listPhotoUrl) =>
      call(listPhotoUrl: listPhotoUrl);

  @override
  ShoppingList receiptPaisa(int? receiptPaisa) =>
      call(receiptPaisa: receiptPaisa);

  @override
  ShoppingList receiptPhotoUrls(List<String> receiptPhotoUrls) =>
      call(receiptPhotoUrls: receiptPhotoUrls);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ShoppingList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ShoppingList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ShoppingList call({
    Object? bookingId = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? budgetPaisa = const $CopyWithPlaceholder(),
    Object? listPhotoUrl = const $CopyWithPlaceholder(),
    Object? receiptPaisa = const $CopyWithPlaceholder(),
    Object? receiptPhotoUrls = const $CopyWithPlaceholder(),
  }) {
    return ShoppingList(
      bookingId: bookingId == const $CopyWithPlaceholder() || bookingId == null
          ? _value.bookingId
          // ignore: cast_nullable_to_non_nullable
          : bookingId as String,
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<ShoppingItem>,
      budgetPaisa:
          budgetPaisa == const $CopyWithPlaceholder() || budgetPaisa == null
          ? _value.budgetPaisa
          // ignore: cast_nullable_to_non_nullable
          : budgetPaisa as int,
      listPhotoUrl: listPhotoUrl == const $CopyWithPlaceholder()
          ? _value.listPhotoUrl
          // ignore: cast_nullable_to_non_nullable
          : listPhotoUrl as String?,
      receiptPaisa: receiptPaisa == const $CopyWithPlaceholder()
          ? _value.receiptPaisa
          // ignore: cast_nullable_to_non_nullable
          : receiptPaisa as int?,
      receiptPhotoUrls:
          receiptPhotoUrls == const $CopyWithPlaceholder() ||
              receiptPhotoUrls == null
          ? _value.receiptPhotoUrls
          // ignore: cast_nullable_to_non_nullable
          : receiptPhotoUrls as List<String>,
    );
  }
}

extension $ShoppingListCopyWith on ShoppingList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfShoppingList.copyWith(...)` or `instanceOfShoppingList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ShoppingListCWProxy get copyWith => _$ShoppingListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShoppingList _$ShoppingListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ShoppingList', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'bookingId',
          'items',
          'budgetPaisa',
          'receiptPhotoUrls',
        ],
      );
      final val = ShoppingList(
        bookingId: $checkedConvert('bookingId', (v) => v as String),
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => ShoppingItem.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        budgetPaisa: $checkedConvert('budgetPaisa', (v) => (v as num).toInt()),
        listPhotoUrl: $checkedConvert('listPhotoUrl', (v) => v as String?),
        receiptPaisa: $checkedConvert(
          'receiptPaisa',
          (v) => (v as num?)?.toInt(),
        ),
        receiptPhotoUrls: $checkedConvert(
          'receiptPhotoUrls',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ShoppingListToJson(ShoppingList instance) =>
    <String, dynamic>{
      'bookingId': instance.bookingId,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'budgetPaisa': instance.budgetPaisa,
      'listPhotoUrl': ?instance.listPhotoUrl,
      'receiptPaisa': ?instance.receiptPaisa,
      'receiptPhotoUrls': instance.receiptPhotoUrls,
    };
