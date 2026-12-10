// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_photo.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MenuPhotoCWProxy {
  MenuPhoto id(String id);

  MenuPhoto status(MenuPhotoStatus status);

  MenuPhoto url(String url);

  MenuPhoto rejectionReason(String? rejectionReason);

  MenuPhoto createdAt(DateTime createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MenuPhoto(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MenuPhoto(...).copyWith(id: 12, name: "My name")
  /// ```
  MenuPhoto call({
    String id,
    MenuPhotoStatus status,
    String url,
    String? rejectionReason,
    DateTime createdAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMenuPhoto.copyWith(...)` or call `instanceOfMenuPhoto.copyWith.fieldName(value)` for a single field.
class _$MenuPhotoCWProxyImpl implements _$MenuPhotoCWProxy {
  const _$MenuPhotoCWProxyImpl(this._value);

  final MenuPhoto _value;

  @override
  MenuPhoto id(String id) => call(id: id);

  @override
  MenuPhoto status(MenuPhotoStatus status) => call(status: status);

  @override
  MenuPhoto url(String url) => call(url: url);

  @override
  MenuPhoto rejectionReason(String? rejectionReason) =>
      call(rejectionReason: rejectionReason);

  @override
  MenuPhoto createdAt(DateTime createdAt) => call(createdAt: createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MenuPhoto(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MenuPhoto(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MenuPhoto call({
    Object? id = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
    Object? rejectionReason = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return MenuPhoto(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as MenuPhotoStatus,
      url: url == const $CopyWithPlaceholder() || url == null
          ? _value.url
          // ignore: cast_nullable_to_non_nullable
          : url as String,
      rejectionReason: rejectionReason == const $CopyWithPlaceholder()
          ? _value.rejectionReason
          // ignore: cast_nullable_to_non_nullable
          : rejectionReason as String?,
      createdAt: createdAt == const $CopyWithPlaceholder() || createdAt == null
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $MenuPhotoCopyWith on MenuPhoto {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMenuPhoto.copyWith(...)` or `instanceOfMenuPhoto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MenuPhotoCWProxy get copyWith => _$MenuPhotoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MenuPhoto _$MenuPhotoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MenuPhoto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'status', 'url', 'createdAt']);
  final val = MenuPhoto(
    id: $checkedConvert('id', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$MenuPhotoStatusEnumMap, v),
    ),
    url: $checkedConvert('url', (v) => v as String),
    rejectionReason: $checkedConvert('rejectionReason', (v) => v as String?),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$MenuPhotoToJson(MenuPhoto instance) => <String, dynamic>{
  'id': instance.id,
  'status': _$MenuPhotoStatusEnumMap[instance.status]!,
  'url': instance.url,
  'rejectionReason': ?instance.rejectionReason,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$MenuPhotoStatusEnumMap = {
  MenuPhotoStatus.pending: 'pending',
  MenuPhotoStatus.approved: 'approved',
  MenuPhotoStatus.rejected: 'rejected',
};
