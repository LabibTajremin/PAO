// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verification_section.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$VerificationSectionCWProxy {
  VerificationSection itemType(ItemType itemType);

  VerificationSection pending(int pending);

  VerificationSection unclaimed(int unclaimed);

  VerificationSection oldestSubmittedAt(DateTime? oldestSubmittedAt);

  VerificationSection reviewers(List<SectionReviewer> reviewers);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `VerificationSection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// VerificationSection(...).copyWith(id: 12, name: "My name")
  /// ```
  VerificationSection call({
    ItemType itemType,
    int pending,
    int unclaimed,
    DateTime? oldestSubmittedAt,
    List<SectionReviewer> reviewers,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfVerificationSection.copyWith(...)` or call `instanceOfVerificationSection.copyWith.fieldName(value)` for a single field.
class _$VerificationSectionCWProxyImpl implements _$VerificationSectionCWProxy {
  const _$VerificationSectionCWProxyImpl(this._value);

  final VerificationSection _value;

  @override
  VerificationSection itemType(ItemType itemType) => call(itemType: itemType);

  @override
  VerificationSection pending(int pending) => call(pending: pending);

  @override
  VerificationSection unclaimed(int unclaimed) => call(unclaimed: unclaimed);

  @override
  VerificationSection oldestSubmittedAt(DateTime? oldestSubmittedAt) =>
      call(oldestSubmittedAt: oldestSubmittedAt);

  @override
  VerificationSection reviewers(List<SectionReviewer> reviewers) =>
      call(reviewers: reviewers);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `VerificationSection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// VerificationSection(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  VerificationSection call({
    Object? itemType = const $CopyWithPlaceholder(),
    Object? pending = const $CopyWithPlaceholder(),
    Object? unclaimed = const $CopyWithPlaceholder(),
    Object? oldestSubmittedAt = const $CopyWithPlaceholder(),
    Object? reviewers = const $CopyWithPlaceholder(),
  }) {
    return VerificationSection(
      itemType: itemType == const $CopyWithPlaceholder() || itemType == null
          ? _value.itemType
          // ignore: cast_nullable_to_non_nullable
          : itemType as ItemType,
      pending: pending == const $CopyWithPlaceholder() || pending == null
          ? _value.pending
          // ignore: cast_nullable_to_non_nullable
          : pending as int,
      unclaimed: unclaimed == const $CopyWithPlaceholder() || unclaimed == null
          ? _value.unclaimed
          // ignore: cast_nullable_to_non_nullable
          : unclaimed as int,
      oldestSubmittedAt: oldestSubmittedAt == const $CopyWithPlaceholder()
          ? _value.oldestSubmittedAt
          // ignore: cast_nullable_to_non_nullable
          : oldestSubmittedAt as DateTime?,
      reviewers: reviewers == const $CopyWithPlaceholder() || reviewers == null
          ? _value.reviewers
          // ignore: cast_nullable_to_non_nullable
          : reviewers as List<SectionReviewer>,
    );
  }
}

extension $VerificationSectionCopyWith on VerificationSection {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfVerificationSection.copyWith(...)` or `instanceOfVerificationSection.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$VerificationSectionCWProxy get copyWith =>
      _$VerificationSectionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerificationSection _$VerificationSectionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('VerificationSection', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['itemType', 'pending', 'unclaimed', 'reviewers'],
      );
      final val = VerificationSection(
        itemType: $checkedConvert(
          'itemType',
          (v) => $enumDecode(_$ItemTypeEnumMap, v),
        ),
        pending: $checkedConvert('pending', (v) => (v as num).toInt()),
        unclaimed: $checkedConvert('unclaimed', (v) => (v as num).toInt()),
        oldestSubmittedAt: $checkedConvert(
          'oldestSubmittedAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
        reviewers: $checkedConvert(
          'reviewers',
          (v) => (v as List<dynamic>)
              .map((e) => SectionReviewer.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$VerificationSectionToJson(
  VerificationSection instance,
) => <String, dynamic>{
  'itemType': _$ItemTypeEnumMap[instance.itemType]!,
  'pending': instance.pending,
  'unclaimed': instance.unclaimed,
  'oldestSubmittedAt': ?instance.oldestSubmittedAt?.toIso8601String(),
  'reviewers': instance.reviewers.map((e) => e.toJson()).toList(),
};

const _$ItemTypeEnumMap = {
  ItemType.nid: 'nid',
  ItemType.selfie: 'selfie',
  ItemType.policeClearance: 'police_clearance',
  ItemType.address: 'address',
  ItemType.emergencyContact: 'emergency_contact',
  ItemType.skillProof: 'skill_proof',
  ItemType.serviceArea: 'service_area',
  ItemType.codeOfConduct: 'code_of_conduct',
};
