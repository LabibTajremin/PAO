// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CallListCWProxy {
  CallList items(List<Call> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CallList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CallList(...).copyWith(id: 12, name: "My name")
  /// ```
  CallList call({List<Call> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCallList.copyWith(...)` or call `instanceOfCallList.copyWith.fieldName(value)` for a single field.
class _$CallListCWProxyImpl implements _$CallListCWProxy {
  const _$CallListCWProxyImpl(this._value);

  final CallList _value;

  @override
  CallList items(List<Call> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CallList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CallList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CallList call({Object? items = const $CopyWithPlaceholder()}) {
    return CallList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<Call>,
    );
  }
}

extension $CallListCopyWith on CallList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCallList.copyWith(...)` or `instanceOfCallList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CallListCWProxy get copyWith => _$CallListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CallList _$CallListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CallList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = CallList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => Call.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CallListToJson(CallList instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
};
