// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'section_reviewer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SectionReviewerCWProxy {
  SectionReviewer id(String id);

  SectionReviewer name(String name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SectionReviewer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SectionReviewer(...).copyWith(id: 12, name: "My name")
  /// ```
  SectionReviewer call({String id, String name});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSectionReviewer.copyWith(...)` or call `instanceOfSectionReviewer.copyWith.fieldName(value)` for a single field.
class _$SectionReviewerCWProxyImpl implements _$SectionReviewerCWProxy {
  const _$SectionReviewerCWProxyImpl(this._value);

  final SectionReviewer _value;

  @override
  SectionReviewer id(String id) => call(id: id);

  @override
  SectionReviewer name(String name) => call(name: name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SectionReviewer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SectionReviewer(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SectionReviewer call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return SectionReviewer(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $SectionReviewerCopyWith on SectionReviewer {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSectionReviewer.copyWith(...)` or `instanceOfSectionReviewer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SectionReviewerCWProxy get copyWith => _$SectionReviewerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SectionReviewer _$SectionReviewerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SectionReviewer', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name']);
      final val = SectionReviewer(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SectionReviewerToJson(SectionReviewer instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};
