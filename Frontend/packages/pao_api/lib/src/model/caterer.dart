//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/caterer_card.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'caterer.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class Caterer {
  /// Returns a new [Caterer] instance.
  Caterer({
    required this.card,

    required this.minBoxes,

    required this.minGuests,

    required this.photoUrls,
  });

  @JsonKey(name: r'card', required: true, includeIfNull: false)
  final CatererCard card;

  @JsonKey(name: r'minBoxes', required: true, includeIfNull: false)
  final int minBoxes;

  @JsonKey(name: r'minGuests', required: true, includeIfNull: false)
  final int minGuests;

  /// Approved menu photos only.
  @JsonKey(name: r'photoUrls', required: true, includeIfNull: false)
  final List<String> photoUrls;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Caterer &&
            runtimeType == other.runtimeType &&
            equals(
              [card, minBoxes, minGuests, photoUrls],
              [other.card, other.minBoxes, other.minGuests, other.photoUrls],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([card, minBoxes, minGuests, photoUrls]);

  factory Caterer.fromJson(Map<String, dynamic> json) =>
      _$CatererFromJson(json);

  Map<String, dynamic> toJson() => _$CatererToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
