// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_badge.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$HomeBadgeCWProxy {
  HomeBadge kind(HomeBadgeKindEnum kind);

  HomeBadge text(LocalizedText? text);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HomeBadge(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HomeBadge(...).copyWith(id: 12, name: "My name")
  /// ```
  HomeBadge call({HomeBadgeKindEnum kind, LocalizedText? text});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfHomeBadge.copyWith(...)` or call `instanceOfHomeBadge.copyWith.fieldName(value)` for a single field.
class _$HomeBadgeCWProxyImpl implements _$HomeBadgeCWProxy {
  const _$HomeBadgeCWProxyImpl(this._value);

  final HomeBadge _value;

  @override
  HomeBadge kind(HomeBadgeKindEnum kind) => call(kind: kind);

  @override
  HomeBadge text(LocalizedText? text) => call(text: text);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `HomeBadge(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// HomeBadge(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  HomeBadge call({
    Object? kind = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
  }) {
    return HomeBadge(
      kind: kind == const $CopyWithPlaceholder() || kind == null
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as HomeBadgeKindEnum,
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as LocalizedText?,
    );
  }
}

extension $HomeBadgeCopyWith on HomeBadge {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfHomeBadge.copyWith(...)` or `instanceOfHomeBadge.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$HomeBadgeCWProxy get copyWith => _$HomeBadgeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeBadge _$HomeBadgeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('HomeBadge', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['kind']);
      final val = HomeBadge(
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(_$HomeBadgeKindEnumEnumMap, v),
        ),
        text: $checkedConvert(
          'text',
          (v) => v == null
              ? null
              : LocalizedText.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$HomeBadgeToJson(HomeBadge instance) => <String, dynamic>{
  'kind': _$HomeBadgeKindEnumEnumMap[instance.kind]!,
  'text': ?instance.text?.toJson(),
};

const _$HomeBadgeKindEnumEnumMap = {
  HomeBadgeKindEnum.promo: 'promo',
  HomeBadgeKindEnum.mostBooked: 'most_booked',
  HomeBadgeKindEnum.new_: 'new',
  HomeBadgeKindEnum.custom: 'custom',
};
