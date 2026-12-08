//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'caterer_card.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CatererCard {
  /// Returns a new [CatererCard] instance.
  CatererCard({
    required this.id,

    required this.name,

    required this.rating,

    required this.ratingCount,

    required this.office,

    required this.party,

    required this.days,

    required this.radiusKm,

    required this.fromPaisa,

    required this.distanceM,

    this.photoUrl,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'rating', required: true, includeIfNull: false)
  final double rating;

  @JsonKey(name: r'ratingCount', required: true, includeIfNull: false)
  final int ratingCount;

  @JsonKey(name: r'office', required: true, includeIfNull: false)
  final bool office;

  @JsonKey(name: r'party', required: true, includeIfNull: false)
  final bool party;

  @JsonKey(name: r'days', required: true, includeIfNull: false)
  final List<int> days;

  @JsonKey(name: r'radiusKm', required: true, includeIfNull: false)
  final int radiusKm;

  /// Amount in paisa (1 BDT = 100 paisa). Never a float (04-decisions.md E9).
  @JsonKey(name: r'fromPaisa', required: true, includeIfNull: false)
  final int fromPaisa;

  @JsonKey(name: r'distanceM', required: true, includeIfNull: false)
  final int distanceM;

  /// The first approved menu photo.
  @JsonKey(name: r'photoUrl', required: false, includeIfNull: false)
  final String? photoUrl;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CatererCard &&
            runtimeType == other.runtimeType &&
            equals(
              [
                id,
                name,
                rating,
                ratingCount,
                office,
                party,
                days,
                radiusKm,
                fromPaisa,
                distanceM,
                photoUrl,
              ],
              [
                other.id,
                other.name,
                other.rating,
                other.ratingCount,
                other.office,
                other.party,
                other.days,
                other.radiusKm,
                other.fromPaisa,
                other.distanceM,
                other.photoUrl,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        id,
        name,
        rating,
        ratingCount,
        office,
        party,
        days,
        radiusKm,
        fromPaisa,
        distanceM,
        photoUrl,
      ]);

  factory CatererCard.fromJson(Map<String, dynamic> json) =>
      _$CatererCardFromJson(json);

  Map<String, dynamic> toJson() => _$CatererCardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
