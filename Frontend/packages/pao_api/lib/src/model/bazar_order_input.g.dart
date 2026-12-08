// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bazar_order_input.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BazarOrderInputCWProxy {
  BazarOrderInput booking(BookingCreate booking);

  BazarOrderInput list(ShoppingListInput list);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BazarOrderInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BazarOrderInput(...).copyWith(id: 12, name: "My name")
  /// ```
  BazarOrderInput call({BookingCreate booking, ShoppingListInput list});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBazarOrderInput.copyWith(...)` or call `instanceOfBazarOrderInput.copyWith.fieldName(value)` for a single field.
class _$BazarOrderInputCWProxyImpl implements _$BazarOrderInputCWProxy {
  const _$BazarOrderInputCWProxyImpl(this._value);

  final BazarOrderInput _value;

  @override
  BazarOrderInput booking(BookingCreate booking) => call(booking: booking);

  @override
  BazarOrderInput list(ShoppingListInput list) => call(list: list);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BazarOrderInput(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BazarOrderInput(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BazarOrderInput call({
    Object? booking = const $CopyWithPlaceholder(),
    Object? list = const $CopyWithPlaceholder(),
  }) {
    return BazarOrderInput(
      booking: booking == const $CopyWithPlaceholder() || booking == null
          ? _value.booking
          // ignore: cast_nullable_to_non_nullable
          : booking as BookingCreate,
      list: list == const $CopyWithPlaceholder() || list == null
          ? _value.list
          // ignore: cast_nullable_to_non_nullable
          : list as ShoppingListInput,
    );
  }
}

extension $BazarOrderInputCopyWith on BazarOrderInput {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBazarOrderInput.copyWith(...)` or `instanceOfBazarOrderInput.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BazarOrderInputCWProxy get copyWith => _$BazarOrderInputCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BazarOrderInput _$BazarOrderInputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BazarOrderInput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['booking', 'list']);
      final val = BazarOrderInput(
        booking: $checkedConvert(
          'booking',
          (v) => BookingCreate.fromJson(v as Map<String, dynamic>),
        ),
        list: $checkedConvert(
          'list',
          (v) => ShoppingListInput.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BazarOrderInputToJson(BazarOrderInput instance) =>
    <String, dynamic>{
      'booking': instance.booking.toJson(),
      'list': instance.list.toJson(),
    };
