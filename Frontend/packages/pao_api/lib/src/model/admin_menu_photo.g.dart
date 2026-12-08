// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_menu_photo.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminMenuPhotoCWProxy {
  AdminMenuPhoto id(String id);

  AdminMenuPhoto providerId(String providerId);

  AdminMenuPhoto providerName(String providerName);

  AdminMenuPhoto status(MenuPhotoStatus status);

  AdminMenuPhoto url(String url);

  AdminMenuPhoto rejectionReason(String? rejectionReason);

  AdminMenuPhoto createdAt(DateTime createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminMenuPhoto(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminMenuPhoto(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminMenuPhoto call({
    String id,
    String providerId,
    String providerName,
    MenuPhotoStatus status,
    String url,
    String? rejectionReason,
    DateTime createdAt,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminMenuPhoto.copyWith(...)` or call `instanceOfAdminMenuPhoto.copyWith.fieldName(value)` for a single field.
class _$AdminMenuPhotoCWProxyImpl implements _$AdminMenuPhotoCWProxy {
  const _$AdminMenuPhotoCWProxyImpl(this._value);

  final AdminMenuPhoto _value;

  @override
  AdminMenuPhoto id(String id) => call(id: id);

  @override
  AdminMenuPhoto providerId(String providerId) => call(providerId: providerId);

  @override
  AdminMenuPhoto providerName(String providerName) =>
      call(providerName: providerName);

  @override
  AdminMenuPhoto status(MenuPhotoStatus status) => call(status: status);

  @override
  AdminMenuPhoto url(String url) => call(url: url);

  @override
  AdminMenuPhoto rejectionReason(String? rejectionReason) =>
      call(rejectionReason: rejectionReason);

  @override
  AdminMenuPhoto createdAt(DateTime createdAt) => call(createdAt: createdAt);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminMenuPhoto(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminMenuPhoto(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminMenuPhoto call({
    Object? id = const $CopyWithPlaceholder(),
    Object? providerId = const $CopyWithPlaceholder(),
    Object? providerName = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
    Object? rejectionReason = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return AdminMenuPhoto(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      providerId:
          providerId == const $CopyWithPlaceholder() || providerId == null
          ? _value.providerId
          // ignore: cast_nullable_to_non_nullable
          : providerId as String,
      providerName:
          providerName == const $CopyWithPlaceholder() || providerName == null
          ? _value.providerName
          // ignore: cast_nullable_to_non_nullable
          : providerName as String,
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

extension $AdminMenuPhotoCopyWith on AdminMenuPhoto {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminMenuPhoto.copyWith(...)` or `instanceOfAdminMenuPhoto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminMenuPhotoCWProxy get copyWith => _$AdminMenuPhotoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminMenuPhoto _$AdminMenuPhotoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminMenuPhoto', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'providerId',
      'providerName',
      'status',
      'url',
      'createdAt',
    ],
  );
  final val = AdminMenuPhoto(
    id: $checkedConvert('id', (v) => v as String),
    providerId: $checkedConvert('providerId', (v) => v as String),
    providerName: $checkedConvert('providerName', (v) => v as String),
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

Map<String, dynamic> _$AdminMenuPhotoToJson(AdminMenuPhoto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'providerId': instance.providerId,
      'providerName': instance.providerName,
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
