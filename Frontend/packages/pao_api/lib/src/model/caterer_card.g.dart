// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'caterer_card.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CatererCardCWProxy {
  CatererCard id(String id);

  CatererCard name(String name);

  CatererCard rating(double rating);

  CatererCard ratingCount(int ratingCount);

  CatererCard office(bool office);

  CatererCard party(bool party);

  CatererCard days(List<int> days);

  CatererCard radiusKm(int radiusKm);

  CatererCard fromPaisa(int fromPaisa);

  CatererCard distanceM(int distanceM);

  CatererCard photoUrl(String? photoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CatererCard(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CatererCard(...).copyWith(id: 12, name: "My name")
  /// ```
  CatererCard call({
    String id,
    String name,
    double rating,
    int ratingCount,
    bool office,
    bool party,
    List<int> days,
    int radiusKm,
    int fromPaisa,
    int distanceM,
    String? photoUrl,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCatererCard.copyWith(...)` or call `instanceOfCatererCard.copyWith.fieldName(value)` for a single field.
class _$CatererCardCWProxyImpl implements _$CatererCardCWProxy {
  const _$CatererCardCWProxyImpl(this._value);

  final CatererCard _value;

  @override
  CatererCard id(String id) => call(id: id);

  @override
  CatererCard name(String name) => call(name: name);

  @override
  CatererCard rating(double rating) => call(rating: rating);

  @override
  CatererCard ratingCount(int ratingCount) => call(ratingCount: ratingCount);

  @override
  CatererCard office(bool office) => call(office: office);

  @override
  CatererCard party(bool party) => call(party: party);

  @override
  CatererCard days(List<int> days) => call(days: days);

  @override
  CatererCard radiusKm(int radiusKm) => call(radiusKm: radiusKm);

  @override
  CatererCard fromPaisa(int fromPaisa) => call(fromPaisa: fromPaisa);

  @override
  CatererCard distanceM(int distanceM) => call(distanceM: distanceM);

  @override
  CatererCard photoUrl(String? photoUrl) => call(photoUrl: photoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CatererCard(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CatererCard(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CatererCard call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? rating = const $CopyWithPlaceholder(),
    Object? ratingCount = const $CopyWithPlaceholder(),
    Object? office = const $CopyWithPlaceholder(),
    Object? party = const $CopyWithPlaceholder(),
    Object? days = const $CopyWithPlaceholder(),
    Object? radiusKm = const $CopyWithPlaceholder(),
    Object? fromPaisa = const $CopyWithPlaceholder(),
    Object? distanceM = const $CopyWithPlaceholder(),
    Object? photoUrl = const $CopyWithPlaceholder(),
  }) {
    return CatererCard(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      rating: rating == const $CopyWithPlaceholder() || rating == null
          ? _value.rating
          // ignore: cast_nullable_to_non_nullable
          : rating as double,
      ratingCount:
          ratingCount == const $CopyWithPlaceholder() || ratingCount == null
          ? _value.ratingCount
          // ignore: cast_nullable_to_non_nullable
          : ratingCount as int,
      office: office == const $CopyWithPlaceholder() || office == null
          ? _value.office
          // ignore: cast_nullable_to_non_nullable
          : office as bool,
      party: party == const $CopyWithPlaceholder() || party == null
          ? _value.party
          // ignore: cast_nullable_to_non_nullable
          : party as bool,
      days: days == const $CopyWithPlaceholder() || days == null
          ? _value.days
          // ignore: cast_nullable_to_non_nullable
          : days as List<int>,
      radiusKm: radiusKm == const $CopyWithPlaceholder() || radiusKm == null
          ? _value.radiusKm
          // ignore: cast_nullable_to_non_nullable
          : radiusKm as int,
      fromPaisa: fromPaisa == const $CopyWithPlaceholder() || fromPaisa == null
          ? _value.fromPaisa
          // ignore: cast_nullable_to_non_nullable
          : fromPaisa as int,
      distanceM: distanceM == const $CopyWithPlaceholder() || distanceM == null
          ? _value.distanceM
          // ignore: cast_nullable_to_non_nullable
          : distanceM as int,
      photoUrl: photoUrl == const $CopyWithPlaceholder()
          ? _value.photoUrl
          // ignore: cast_nullable_to_non_nullable
          : photoUrl as String?,
    );
  }
}

extension $CatererCardCopyWith on CatererCard {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCatererCard.copyWith(...)` or `instanceOfCatererCard.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CatererCardCWProxy get copyWith => _$CatererCardCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatererCard _$CatererCardFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CatererCard', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'name',
          'rating',
          'ratingCount',
          'office',
          'party',
          'days',
          'radiusKm',
          'fromPaisa',
          'distanceM',
        ],
      );
      final val = CatererCard(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        rating: $checkedConvert('rating', (v) => (v as num).toDouble()),
        ratingCount: $checkedConvert('ratingCount', (v) => (v as num).toInt()),
        office: $checkedConvert('office', (v) => v as bool),
        party: $checkedConvert('party', (v) => v as bool),
        days: $checkedConvert(
          'days',
          (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
        ),
        radiusKm: $checkedConvert('radiusKm', (v) => (v as num).toInt()),
        fromPaisa: $checkedConvert('fromPaisa', (v) => (v as num).toInt()),
        distanceM: $checkedConvert('distanceM', (v) => (v as num).toInt()),
        photoUrl: $checkedConvert('photoUrl', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CatererCardToJson(CatererCard instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'rating': instance.rating,
      'ratingCount': instance.ratingCount,
      'office': instance.office,
      'party': instance.party,
      'days': instance.days,
      'radiusKm': instance.radiusKm,
      'fromPaisa': instance.fromPaisa,
      'distanceM': instance.distanceM,
      'photoUrl': ?instance.photoUrl,
    };
