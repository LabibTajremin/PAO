//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/localized_text.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'home_badge.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HomeBadge {
  /// Returns a new [HomeBadge] instance.
  HomeBadge({required this.kind, this.text});

  @JsonKey(name: r'kind', required: true, includeIfNull: false)
  final HomeBadgeKindEnum kind;

  @JsonKey(name: r'text', required: false, includeIfNull: false)
  final LocalizedText? text;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HomeBadge &&
            runtimeType == other.runtimeType &&
            equals([kind, text], [other.kind, other.text]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([kind, text]);

  factory HomeBadge.fromJson(Map<String, dynamic> json) =>
      _$HomeBadgeFromJson(json);

  Map<String, dynamic> toJson() => _$HomeBadgeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum HomeBadgeKindEnum {
  @JsonValue(r'promo')
  promo(r'promo'),
  @JsonValue(r'most_booked')
  mostBooked(r'most_booked'),
  @JsonValue(r'new')
  new_(r'new'),
  @JsonValue(r'custom')
  custom(r'custom');

  const HomeBadgeKindEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
