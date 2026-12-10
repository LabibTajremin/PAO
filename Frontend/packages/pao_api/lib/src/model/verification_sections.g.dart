// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verification_sections.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$VerificationSectionsCWProxy {
  VerificationSections items(List<VerificationSection> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `VerificationSections(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// VerificationSections(...).copyWith(id: 12, name: "My name")
  /// ```
  VerificationSections call({List<VerificationSection> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfVerificationSections.copyWith(...)` or call `instanceOfVerificationSections.copyWith.fieldName(value)` for a single field.
class _$VerificationSectionsCWProxyImpl
    implements _$VerificationSectionsCWProxy {
  const _$VerificationSectionsCWProxyImpl(this._value);

  final VerificationSections _value;

  @override
  VerificationSections items(List<VerificationSection> items) =>
      call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `VerificationSections(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// VerificationSections(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  VerificationSections call({Object? items = const $CopyWithPlaceholder()}) {
    return VerificationSections(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<VerificationSection>,
    );
  }
}

extension $VerificationSectionsCopyWith on VerificationSections {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfVerificationSections.copyWith(...)` or `instanceOfVerificationSections.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$VerificationSectionsCWProxy get copyWith =>
      _$VerificationSectionsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerificationSections _$VerificationSectionsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('VerificationSections', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['items']);
  final val = VerificationSections(
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => VerificationSection.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$VerificationSectionsToJson(
  VerificationSections instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
