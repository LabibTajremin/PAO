// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inbox_message.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InboxMessageCWProxy {
  InboxMessage id(String id);

  InboxMessage kind(InboxKind kind);

  InboxMessage title(String title);

  InboxMessage body(String body);

  InboxMessage code(String? code);

  InboxMessage discountPercent(int? discountPercent);

  InboxMessage discountCapPaisa(int? discountCapPaisa);

  InboxMessage expiresAt(DateTime? expiresAt);

  InboxMessage read(bool read);

  InboxMessage createdAt(DateTime createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InboxMessage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InboxMessage(...).copyWith(id: 12, name: "My name")
  /// ```
  InboxMessage call({
    String id,
    InboxKind kind,
    String title,
    String body,
    String? code,
    int? discountPercent,
    int? discountCapPaisa,
    DateTime? expiresAt,
    bool read,
    DateTime createdAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfInboxMessage.copyWith(...)` or call `instanceOfInboxMessage.copyWith.fieldName(value)` for a single field.
class _$InboxMessageCWProxyImpl implements _$InboxMessageCWProxy {
  const _$InboxMessageCWProxyImpl(this._value);

  final InboxMessage _value;

  @override
  InboxMessage id(String id) => call(id: id);

  @override
  InboxMessage kind(InboxKind kind) => call(kind: kind);

  @override
  InboxMessage title(String title) => call(title: title);

  @override
  InboxMessage body(String body) => call(body: body);

  @override
  InboxMessage code(String? code) => call(code: code);

  @override
  InboxMessage discountPercent(int? discountPercent) =>
      call(discountPercent: discountPercent);

  @override
  InboxMessage discountCapPaisa(int? discountCapPaisa) =>
      call(discountCapPaisa: discountCapPaisa);

  @override
  InboxMessage expiresAt(DateTime? expiresAt) => call(expiresAt: expiresAt);

  @override
  InboxMessage read(bool read) => call(read: read);

  @override
  InboxMessage createdAt(DateTime createdAt) => call(createdAt: createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `InboxMessage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// InboxMessage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  InboxMessage call({
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? body = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? discountPercent = const $CopyWithPlaceholder(),
    Object? discountCapPaisa = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
    Object? read = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return InboxMessage(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder() || kind == null
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as InboxKind,
      title: title == const $CopyWithPlaceholder() || title == null
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String,
      body: body == const $CopyWithPlaceholder() || body == null
          ? _value.body
          // ignore: cast_nullable_to_non_nullable
          : body as String,
      code: code == const $CopyWithPlaceholder()
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String?,
      discountPercent: discountPercent == const $CopyWithPlaceholder()
          ? _value.discountPercent
          // ignore: cast_nullable_to_non_nullable
          : discountPercent as int?,
      discountCapPaisa: discountCapPaisa == const $CopyWithPlaceholder()
          ? _value.discountCapPaisa
          // ignore: cast_nullable_to_non_nullable
          : discountCapPaisa as int?,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as DateTime?,
      read: read == const $CopyWithPlaceholder() || read == null
          ? _value.read
          // ignore: cast_nullable_to_non_nullable
          : read as bool,
      createdAt: createdAt == const $CopyWithPlaceholder() || createdAt == null
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $InboxMessageCopyWith on InboxMessage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfInboxMessage.copyWith(...)` or `instanceOfInboxMessage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InboxMessageCWProxy get copyWith => _$InboxMessageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InboxMessage _$InboxMessageFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('InboxMessage', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'kind', 'title', 'body', 'read', 'createdAt'],
  );
  final val = InboxMessage(
    id: $checkedConvert('id', (v) => v as String),
    kind: $checkedConvert('kind', (v) => $enumDecode(_$InboxKindEnumMap, v)),
    title: $checkedConvert('title', (v) => v as String),
    body: $checkedConvert('body', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String?),
    discountPercent: $checkedConvert(
      'discountPercent',
      (v) => (v as num?)?.toInt(),
    ),
    discountCapPaisa: $checkedConvert(
      'discountCapPaisa',
      (v) => (v as num?)?.toInt(),
    ),
    expiresAt: $checkedConvert(
      'expiresAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    read: $checkedConvert('read', (v) => v as bool),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$InboxMessageToJson(InboxMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$InboxKindEnumMap[instance.kind]!,
      'title': instance.title,
      'body': instance.body,
      'code': ?instance.code,
      'discountPercent': ?instance.discountPercent,
      'discountCapPaisa': ?instance.discountCapPaisa,
      'expiresAt': ?instance.expiresAt?.toIso8601String(),
      'read': instance.read,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$InboxKindEnumMap = {
  InboxKind.offer: 'offer',
  InboxKind.message: 'message',
};
