// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_session.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CallSessionCWProxy {
  CallSession details(Call details);

  CallSession url(String url);

  CallSession token(String token);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CallSession(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CallSession(...).copyWith(id: 12, name: "My name")
  /// ```
  CallSession call({Call details, String url, String token});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCallSession.copyWith(...)` or call `instanceOfCallSession.copyWith.fieldName(value)` for a single field.
class _$CallSessionCWProxyImpl implements _$CallSessionCWProxy {
  const _$CallSessionCWProxyImpl(this._value);

  final CallSession _value;

  @override
  CallSession details(Call details) => call(details: details);

  @override
  CallSession url(String url) => call(url: url);

  @override
  CallSession token(String token) => call(token: token);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CallSession(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CallSession(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CallSession call({
    Object? details = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
    Object? token = const $CopyWithPlaceholder(),
  }) {
    return CallSession(
      details: details == const $CopyWithPlaceholder() || details == null
          ? _value.details
          // ignore: cast_nullable_to_non_nullable
          : details as Call,
      url: url == const $CopyWithPlaceholder() || url == null
          ? _value.url
          // ignore: cast_nullable_to_non_nullable
          : url as String,
      token: token == const $CopyWithPlaceholder() || token == null
          ? _value.token
          // ignore: cast_nullable_to_non_nullable
          : token as String,
    );
  }
}

extension $CallSessionCopyWith on CallSession {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCallSession.copyWith(...)` or `instanceOfCallSession.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CallSessionCWProxy get copyWith => _$CallSessionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CallSession _$CallSessionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CallSession', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['details', 'url', 'token']);
      final val = CallSession(
        details: $checkedConvert(
          'details',
          (v) => Call.fromJson(v as Map<String, dynamic>),
        ),
        url: $checkedConvert('url', (v) => v as String),
        token: $checkedConvert('token', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CallSessionToJson(CallSession instance) =>
    <String, dynamic>{
      'details': instance.details.toJson(),
      'url': instance.url,
      'token': instance.token,
    };
