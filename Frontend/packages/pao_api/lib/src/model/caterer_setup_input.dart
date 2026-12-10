//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'caterer_setup_input.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CatererSetupInput {
  /// Returns a new [CatererSetupInput] instance.
  CatererSetupInput({
    required this.office,

    required this.party,

    required this.days,

    required this.radiusKm,

    required this.minBoxes,

    required this.minGuests,
  });

  @JsonKey(name: r'office', required: true, includeIfNull: false)
  final bool office;

  @JsonKey(name: r'party', required: true, includeIfNull: false)
  final bool party;

  /// 0 is Sunday.
  @JsonKey(name: r'days', required: true, includeIfNull: false)
  final Set<int> days;

  // minimum: 1
  // maximum: 15
  @JsonKey(name: r'radiusKm', required: true, includeIfNull: false)
  final int radiusKm;

  // minimum: 1
  // maximum: 1000
  @JsonKey(name: r'minBoxes', required: true, includeIfNull: false)
  final int minBoxes;

  // minimum: 1
  // maximum: 2000
  @JsonKey(name: r'minGuests', required: true, includeIfNull: false)
  final int minGuests;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CatererSetupInput &&
            runtimeType == other.runtimeType &&
            equals(
              [office, party, days, radiusKm, minBoxes, minGuests],
              [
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
      mapPropsToHashCode([office, party, days, radiusKm, minBoxes, minGuests]);

  factory CatererSetupInput.fromJson(Map<String, dynamic> json) =>
      _$CatererSetupInputFromJson(json);

  Map<String, dynamic> toJson() => _$CatererSetupInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
