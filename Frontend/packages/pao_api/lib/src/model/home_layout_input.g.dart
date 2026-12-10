// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_layout_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HomeLayoutInputCWProxy {
  HomeLayoutInput items(List<HomeLayoutItem> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HomeLayoutInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HomeLayoutInput(...).copyWith(id: 12, name: "My name")
  /// ```
  HomeLayoutInput call({List<HomeLayoutItem> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfHomeLayoutInput.copyWith(...)` or call `instanceOfHomeLayoutInput.copyWith.fieldName(value)` for a single field.
class _$HomeLayoutInputCWProxyImpl implements _$HomeLayoutInputCWProxy {
  const _$HomeLayoutInputCWProxyImpl(this._value);

  final HomeLayoutInput _value;

  @override
  HomeLayoutInput items(List<HomeLayoutItem> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HomeLayoutInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HomeLayoutInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  HomeLayoutInput call({Object? items = const $CopyWithPlaceholder()}) {
    return HomeLayoutInput(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<HomeLayoutItem>,
    );
  }
}

extension $HomeLayoutInputCopyWith on HomeLayoutInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfHomeLayoutInput.copyWith(...)` or `instanceOfHomeLayoutInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HomeLayoutInputCWProxy get copyWith => _$HomeLayoutInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeLayoutInput _$HomeLayoutInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HomeLayoutInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = HomeLayoutInput(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => HomeLayoutItem.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$HomeLayoutInputToJson(HomeLayoutInput instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
