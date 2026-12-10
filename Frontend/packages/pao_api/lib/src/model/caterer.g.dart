// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'caterer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CatererCWProxy {
  Caterer card(CatererCard card);

  Caterer minBoxes(int minBoxes);

  Caterer minGuests(int minGuests);

  Caterer photoUrls(List<String> photoUrls);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Caterer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Caterer(...).copyWith(id: 12, name: "My name")
  /// ```
  Caterer call({
    CatererCard card,
    int minBoxes,
    int minGuests,
    List<String> photoUrls,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCaterer.copyWith(...)` or call `instanceOfCaterer.copyWith.fieldName(value)` for a single field.
class _$CatererCWProxyImpl implements _$CatererCWProxy {
  const _$CatererCWProxyImpl(this._value);

  final Caterer _value;

  @override
  Caterer card(CatererCard card) => call(card: card);

  @override
  Caterer minBoxes(int minBoxes) => call(minBoxes: minBoxes);

  @override
  Caterer minGuests(int minGuests) => call(minGuests: minGuests);

  @override
  Caterer photoUrls(List<String> photoUrls) => call(photoUrls: photoUrls);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Caterer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Caterer(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Caterer call({
    Object? card = const $CopyWithPlaceholder(),
    Object? minBoxes = const $CopyWithPlaceholder(),
    Object? minGuests = const $CopyWithPlaceholder(),
    Object? photoUrls = const $CopyWithPlaceholder(),
  }) {
    return Caterer(
      card: card == const $CopyWithPlaceholder() || card == null
          ? _value.card
          // ignore: cast_nullable_to_non_nullable
          : card as CatererCard,
      minBoxes: minBoxes == const $CopyWithPlaceholder() || minBoxes == null
          ? _value.minBoxes
          // ignore: cast_nullable_to_non_nullable
          : minBoxes as int,
      minGuests: minGuests == const $CopyWithPlaceholder() || minGuests == null
          ? _value.minGuests
          // ignore: cast_nullable_to_non_nullable
          : minGuests as int,
      photoUrls: photoUrls == const $CopyWithPlaceholder() || photoUrls == null
          ? _value.photoUrls
          // ignore: cast_nullable_to_non_nullable
          : photoUrls as List<String>,
    );
  }
}

extension $CatererCopyWith on Caterer {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCaterer.copyWith(...)` or `instanceOfCaterer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CatererCWProxy get copyWith => _$CatererCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Caterer _$CatererFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Caterer', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['card', 'minBoxes', 'minGuests', 'photoUrls'],
      );
      final val = Caterer(
        card: $checkedConvert(
          'card',
          (v) => CatererCard.fromJson(v as Map<String, dynamic>),
        ),
        minBoxes: $checkedConvert('minBoxes', (v) => (v as num).toInt()),
        minGuests: $checkedConvert('minGuests', (v) => (v as num).toInt()),
        photoUrls: $checkedConvert(
          'photoUrls',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CatererToJson(Caterer instance) => <String, dynamic>{
  'card': instance.card.toJson(),
  'minBoxes': instance.minBoxes,
  'minGuests': instance.minGuests,
  'photoUrls': instance.photoUrls,
};
