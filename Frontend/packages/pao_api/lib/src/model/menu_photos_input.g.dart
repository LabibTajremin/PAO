// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_photos_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MenuPhotosInputCWProxy {
  MenuPhotosInput mediaIds(Set<String> mediaIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MenuPhotosInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MenuPhotosInput(...).copyWith(id: 12, name: "My name")
  /// ```
  MenuPhotosInput call({Set<String> mediaIds});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMenuPhotosInput.copyWith(...)` or call `instanceOfMenuPhotosInput.copyWith.fieldName(value)` for a single field.
class _$MenuPhotosInputCWProxyImpl implements _$MenuPhotosInputCWProxy {
  const _$MenuPhotosInputCWProxyImpl(this._value);

  final MenuPhotosInput _value;

  @override
  MenuPhotosInput mediaIds(Set<String> mediaIds) => call(mediaIds: mediaIds);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MenuPhotosInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MenuPhotosInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MenuPhotosInput call({Object? mediaIds = const $CopyWithPlaceholder()}) {
    return MenuPhotosInput(
      mediaIds: mediaIds == const $CopyWithPlaceholder() || mediaIds == null
          ? _value.mediaIds
          // ignore: cast_nullable_to_non_nullable
          : mediaIds as Set<String>,
    );
  }
}

extension $MenuPhotosInputCopyWith on MenuPhotosInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMenuPhotosInput.copyWith(...)` or `instanceOfMenuPhotosInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MenuPhotosInputCWProxy get copyWith => _$MenuPhotosInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MenuPhotosInput _$MenuPhotosInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MenuPhotosInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['mediaIds']);
      final val = MenuPhotosInput(
        mediaIds: $checkedConvert(
          'mediaIds',
          (v) => (v as List<dynamic>).map((e) => e as String).toSet(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MenuPhotosInputToJson(MenuPhotosInput instance) =>
    <String, dynamic>{'mediaIds': instance.mediaIds.toList()};
