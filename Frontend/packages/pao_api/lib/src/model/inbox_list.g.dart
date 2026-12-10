// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inbox_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InboxListCWProxy {
  InboxList items(List<InboxMessage> items);

  InboxList unreadCount(int unreadCount);

  InboxList nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InboxList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InboxList(...).copyWith(id: 12, name: "My name")
  /// ```
  InboxList call({
    List<InboxMessage> items,
    int unreadCount,
    String? nextCursor,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfInboxList.copyWith(...)` or call `instanceOfInboxList.copyWith.fieldName(value)` for a single field.
class _$InboxListCWProxyImpl implements _$InboxListCWProxy {
  const _$InboxListCWProxyImpl(this._value);

  final InboxList _value;

  @override
  InboxList items(List<InboxMessage> items) => call(items: items);

  @override
  InboxList unreadCount(int unreadCount) => call(unreadCount: unreadCount);

  @override
  InboxList nextCursor(String? nextCursor) => call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InboxList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InboxList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  InboxList call({
    Object? items = const $CopyWithPlaceholder(),
    Object? unreadCount = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return InboxList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<InboxMessage>,
      unreadCount:
          unreadCount == const $CopyWithPlaceholder() || unreadCount == null
          ? _value.unreadCount
          // ignore: cast_nullable_to_non_nullable
          : unreadCount as int,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $InboxListCopyWith on InboxList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfInboxList.copyWith(...)` or `instanceOfInboxList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InboxListCWProxy get copyWith => _$InboxListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InboxList _$InboxListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('InboxList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'unreadCount']);
      final val = InboxList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => InboxMessage.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        unreadCount: $checkedConvert('unreadCount', (v) => (v as num).toInt()),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$InboxListToJson(InboxList instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'unreadCount': instance.unreadCount,
  'nextCursor': ?instance.nextCursor,
};
