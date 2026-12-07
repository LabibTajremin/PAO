//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/home_tile.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'home_layout.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HomeLayout {
  /// Returns a new [HomeLayout] instance.
  HomeLayout({required this.tiles});

  @JsonKey(name: r'tiles', required: true, includeIfNull: false)
  final List<HomeTile> tiles;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HomeLayout &&
            runtimeType == other.runtimeType &&
            equals([tiles], [other.tiles]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([tiles]);

  factory HomeLayout.fromJson(Map<String, dynamic> json) =>
      _$HomeLayoutFromJson(json);

  Map<String, dynamic> toJson() => _$HomeLayoutToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
