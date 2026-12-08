// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CallCWProxy {
  Call id(String id);

  Call bookingId(String bookingId);

  Call callerSide(CallCallerSideEnum callerSide);

  Call status(CallStatusEnum status);

  Call startedAt(DateTime startedAt);

  Call answeredAt(DateTime? answeredAt);

  Call endedAt(DateTime? endedAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Call(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Call(...).copyWith(id: 12, name: "My name")
  /// ```
  Call call({
    String id,
    String bookingId,
    CallCallerSideEnum callerSide,
    CallStatusEnum status,
    DateTime startedAt,
    DateTime? answeredAt,
    DateTime? endedAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCall.copyWith(...)` or call `instanceOfCall.copyWith.fieldName(value)` for a single field.
class _$CallCWProxyImpl implements _$CallCWProxy {
  const _$CallCWProxyImpl(this._value);

  final Call _value;

  @override
  Call id(String id) => call(id: id);

  @override
  Call bookingId(String bookingId) => call(bookingId: bookingId);

  @override
  Call callerSide(CallCallerSideEnum callerSide) =>
      call(callerSide: callerSide);

  @override
  Call status(CallStatusEnum status) => call(status: status);

  @override
  Call startedAt(DateTime startedAt) => call(startedAt: startedAt);

  @override
  Call answeredAt(DateTime? answeredAt) => call(answeredAt: answeredAt);

  @override
  Call endedAt(DateTime? endedAt) => call(endedAt: endedAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Call(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Call(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Call call({
    Object? id = const $CopyWithPlaceholder(),
    Object? bookingId = const $CopyWithPlaceholder(),
    Object? callerSide = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? startedAt = const $CopyWithPlaceholder(),
    Object? answeredAt = const $CopyWithPlaceholder(),
    Object? endedAt = const $CopyWithPlaceholder(),
  }) {
    return Call(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      bookingId: bookingId == const $CopyWithPlaceholder() || bookingId == null
          ? _value.bookingId
          // ignore: cast_nullable_to_non_nullable
          : bookingId as String,
      callerSide:
          callerSide == const $CopyWithPlaceholder() || callerSide == null
          ? _value.callerSide
          // ignore: cast_nullable_to_non_nullable
          : callerSide as CallCallerSideEnum,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CallStatusEnum,
      startedAt: startedAt == const $CopyWithPlaceholder() || startedAt == null
          ? _value.startedAt
          // ignore: cast_nullable_to_non_nullable
          : startedAt as DateTime,
      answeredAt: answeredAt == const $CopyWithPlaceholder()
          ? _value.answeredAt
          // ignore: cast_nullable_to_non_nullable
          : answeredAt as DateTime?,
      endedAt: endedAt == const $CopyWithPlaceholder()
          ? _value.endedAt
          // ignore: cast_nullable_to_non_nullable
          : endedAt as DateTime?,
    );
  }
}

extension $CallCopyWith on Call {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCall.copyWith(...)` or `instanceOfCall.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CallCWProxy get copyWith => _$CallCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Call _$CallFromJson(Map<String, dynamic> json) => $checkedCreate('Call', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'bookingId',
      'callerSide',
      'status',
      'startedAt',
    ],
  );
  final val = Call(
    id: $checkedConvert('id', (v) => v as String),
    bookingId: $checkedConvert('bookingId', (v) => v as String),
    callerSide: $checkedConvert(
      'callerSide',
      (v) => $enumDecode(_$CallCallerSideEnumEnumMap, v),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$CallStatusEnumEnumMap, v),
    ),
    startedAt: $checkedConvert('startedAt', (v) => DateTime.parse(v as String)),
    answeredAt: $checkedConvert(
      'answeredAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    endedAt: $checkedConvert(
      'endedAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$CallToJson(Call instance) => <String, dynamic>{
  'id': instance.id,
  'bookingId': instance.bookingId,
  'callerSide': _$CallCallerSideEnumEnumMap[instance.callerSide]!,
  'status': _$CallStatusEnumEnumMap[instance.status]!,
  'startedAt': instance.startedAt.toIso8601String(),
  'answeredAt': ?instance.answeredAt?.toIso8601String(),
  'endedAt': ?instance.endedAt?.toIso8601String(),
};

const _$CallCallerSideEnumEnumMap = {
  CallCallerSideEnum.customer: 'customer',
  CallCallerSideEnum.provider: 'provider',
};

const _$CallStatusEnumEnumMap = {
  CallStatusEnum.ringing: 'ringing',
  CallStatusEnum.answered: 'answered',
  CallStatusEnum.ended: 'ended',
  CallStatusEnum.missed: 'missed',
  CallStatusEnum.declined: 'declined',
};
