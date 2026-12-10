// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'caterer_setup_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CatererSetupInputCWProxy {
  CatererSetupInput office(bool office);

  CatererSetupInput party(bool party);

  CatererSetupInput days(Set<int> days);

  CatererSetupInput radiusKm(int radiusKm);

  CatererSetupInput minBoxes(int minBoxes);

  CatererSetupInput minGuests(int minGuests);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CatererSetupInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CatererSetupInput(...).copyWith(id: 12, name: "My name")
  /// ```
  CatererSetupInput call({
    bool office,
    bool party,
    Set<int> days,
    int radiusKm,
    int minBoxes,
    int minGuests,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCatererSetupInput.copyWith(...)` or call `instanceOfCatererSetupInput.copyWith.fieldName(value)` for a single field.
class _$CatererSetupInputCWProxyImpl implements _$CatererSetupInputCWProxy {
  const _$CatererSetupInputCWProxyImpl(this._value);

  final CatererSetupInput _value;

  @override
  CatererSetupInput office(bool office) => call(office: office);

  @override
  CatererSetupInput party(bool party) => call(party: party);

  @override
  CatererSetupInput days(Set<int> days) => call(days: days);

  @override
  CatererSetupInput radiusKm(int radiusKm) => call(radiusKm: radiusKm);

  @override
  CatererSetupInput minBoxes(int minBoxes) => call(minBoxes: minBoxes);

  @override
  CatererSetupInput minGuests(int minGuests) => call(minGuests: minGuests);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CatererSetupInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CatererSetupInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CatererSetupInput call({
    Object? office = const $CopyWithPlaceholder(),
    Object? party = const $CopyWithPlaceholder(),
    Object? days = const $CopyWithPlaceholder(),
    Object? radiusKm = const $CopyWithPlaceholder(),
    Object? minBoxes = const $CopyWithPlaceholder(),
    Object? minGuests = const $CopyWithPlaceholder(),
  }) {
    return CatererSetupInput(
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
          : days as Set<int>,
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

extension $CatererSetupInputCopyWith on CatererSetupInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCatererSetupInput.copyWith(...)` or `instanceOfCatererSetupInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CatererSetupInputCWProxy get copyWith =>
      _$CatererSetupInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CatererSetupInput _$CatererSetupInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CatererSetupInput', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'office',
          'party',
          'days',
          'radiusKm',
          'minBoxes',
          'minGuests',
        ],
      );
      final val = CatererSetupInput(
        office: $checkedConvert('office', (v) => v as bool),
        party: $checkedConvert('party', (v) => v as bool),
        days: $checkedConvert(
          'days',
          (v) => (v as List<dynamic>).map((e) => (e as num).toInt()).toSet(),
        ),
        radiusKm: $checkedConvert('radiusKm', (v) => (v as num).toInt()),
        minBoxes: $checkedConvert('minBoxes', (v) => (v as num).toInt()),
        minGuests: $checkedConvert('minGuests', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$CatererSetupInputToJson(CatererSetupInput instance) =>
    <String, dynamic>{
      'office': instance.office,
      'party': instance.party,
      'days': instance.days.toList(),
      'radiusKm': instance.radiusKm,
      'minBoxes': instance.minBoxes,
      'minGuests': instance.minGuests,
    };
