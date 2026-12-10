// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'caterer_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CatererListCWProxy {
  CatererList items(List<CatererCard> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CatererList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CatererList(...).copyWith(id: 12, name: "My name")
  /// ```
  CatererList call({List<CatererCard> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCatererList.copyWith(...)` or call `instanceOfCatererList.copyWith.fieldName(value)` for a single field.
class _$CatererListCWProxyImpl implements _$CatererListCWProxy {
  const _$CatererListCWProxyImpl(this._value);

  final CatererList _value;

  @override
  CatererList items(List<CatererCard> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CatererList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CatererList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CatererList call({Object? items = const $CopyWithPlaceholder()}) {
    return CatererList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<CatererCard>,
    );
  }
}

extension $CatererListCopyWith on CatererList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCatererList.copyWith(...)` or `instanceOfCatererList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CatererListCWProxy get copyWith => _$CatererListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatererList _$CatererListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CatererList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = CatererList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => CatererCard.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CatererListToJson(CatererList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
