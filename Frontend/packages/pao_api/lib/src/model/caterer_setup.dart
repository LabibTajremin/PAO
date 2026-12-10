//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'caterer_setup.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CatererSetup {
  /// Returns a new [CatererSetup] instance.
  CatererSetup({
    required this.saved,

    required this.office,

    required this.party,

    required this.days,

    required this.radiusKm,

    required this.minBoxes,

    required this.minGuests,
  });

  /// False until the partner saves it; the values are defaults.
  @JsonKey(name: r'saved', required: true, includeIfNull: false)
  final bool saved;

  @JsonKey(name: r'office', required: true, includeIfNull: false)
  final bool office;

  @JsonKey(name: r'party', required: true, includeIfNull: false)
  final bool party;

  @JsonKey(name: r'days', required: true, includeIfNull: false)
  final List<int> days;

  @JsonKey(name: r'radiusKm', required: true, includeIfNull: false)
  final int radiusKm;

  @JsonKey(name: r'minBoxes', required: true, includeIfNull: false)
  final int minBoxes;

  @JsonKey(name: r'minGuests', required: true, includeIfNull: false)
  final int minGuests;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CatererSetup &&
            runtimeType == other.runtimeType &&
            equals(
              [saved, office, party, days, radiusKm, minBoxes, minGuests],
              [
                other.saved,
                other.office,
                other.party,
                other.days,
                other.radiusKm,
                other.minBoxes,
                other.minGuests,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        saved,
        office,
        party,
        days,
        radiusKm,
        minBoxes,
        minGuests,
      ]);

  factory CatererSetup.fromJson(Map<String, dynamic> json) =>
      _$CatererSetupFromJson(json);

  Map<String, dynamic> toJson() => _$CatererSetupToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
