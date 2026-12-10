// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'caterer_setup.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CatererSetupCWProxy {
  CatererSetup saved(bool saved);

  CatererSetup office(bool office);

  CatererSetup party(bool party);

  CatererSetup days(List<int> days);

  CatererSetup radiusKm(int radiusKm);

  CatererSetup minBoxes(int minBoxes);

  CatererSetup minGuests(int minGuests);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CatererSetup(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CatererSetup(...).copyWith(id: 12, name: "My name")
  /// ```
  CatererSetup call({
    bool saved,
    bool office,
    bool party,
    List<int> days,
    int radiusKm,
    int minBoxes,
    int minGuests,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCatererSetup.copyWith(...)` or call `instanceOfCatererSetup.copyWith.fieldName(value)` for a single field.
class _$CatererSetupCWProxyImpl implements _$CatererSetupCWProxy {
  const _$CatererSetupCWProxyImpl(this._value);

  final CatererSetup _value;

  @override
  CatererSetup saved(bool saved) => call(saved: saved);

  @override
  CatererSetup office(bool office) => call(office: office);

  @override
  CatererSetup party(bool party) => call(party: party);

  @override
  CatererSetup days(List<int> days) => call(days: days);

  @override
  CatererSetup radiusKm(int radiusKm) => call(radiusKm: radiusKm);

  @override
  CatererSetup minBoxes(int minBoxes) => call(minBoxes: minBoxes);

  @override
  CatererSetup minGuests(int minGuests) => call(minGuests: minGuests);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CatererSetup(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CatererSetup(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CatererSetup call({
    Object? saved = const $CopyWithPlaceholder(),
    Object? office = const $CopyWithPlaceholder(),
    Object? party = const $CopyWithPlaceholder(),
    Object? days = const $CopyWithPlaceholder(),
    Object? radiusKm = const $CopyWithPlaceholder(),
    Object? minBoxes = const $CopyWithPlaceholder(),
    Object? minGuests = const $CopyWithPlaceholder(),
  }) {
    return CatererSetup(
      saved: saved == const $CopyWithPlaceholder() || saved == null
          ? _value.saved
          // ignore: cast_nullable_to_non_nullable
          : saved as bool,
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
      minBoxes: minBoxes == const $CopyWithPlaceholder() || minBoxes == null
          ? _value.minBoxes
          // ignore: cast_nullable_to_non_nullable
          : minBoxes as int,
      minGuests: minGuests == const $CopyWithPlaceholder() || minGuests == null
          ? _value.minGuests
          // ignore: cast_nullable_to_non_nullable
          : minGuests as int,
    );
  }
}

extension $CatererSetupCopyWith on CatererSetup {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCatererSetup.copyWith(...)` or `instanceOfCatererSetup.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CatererSetupCWProxy get copyWith => _$CatererSetupCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatererSetup _$CatererSetupFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CatererSetup', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'saved',
          'office',
          'party',
          'days',
          'radiusKm',
          'minBoxes',
          'minGuests',
        ],
      );
      final val = CatererSetup(
        saved: $checkedConvert('saved', (v) => v as bool),
        office: $checkedConvert('office', (v) => v as bool),
        party: $checkedConvert('party', (v) => v as bool),
        days: $checkedConvert(
          'days',
          (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
        ),
        radiusKm: $checkedConvert('radiusKm', (v) => (v as num).toInt()),
        minBoxes: $checkedConvert('minBoxes', (v) => (v as num).toInt()),
        minGuests: $checkedConvert('minGuests', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$CatererSetupToJson(CatererSetup instance) =>
    <String, dynamic>{
      'saved': instance.saved,
      'office': instance.office,
      'party': instance.party,
      'days': instance.days,
      'radiusKm': instance.radiusKm,
      'minBoxes': instance.minBoxes,
      'minGuests': instance.minGuests,
    };
