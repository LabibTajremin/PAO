//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/payment_section.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'payment_sections.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PaymentSections {
  /// Returns a new [PaymentSections] instance.
  PaymentSections({required this.items});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<PaymentSection> items;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PaymentSections &&
            runtimeType == other.runtimeType &&
            equals([items], [other.items]);
  }

  @override
  int get hashCode => runtimeType.hashCode ^ mapPropsToHashCode([items]);

  factory PaymentSections.fromJson(Map<String, dynamic> json) =>
      _$PaymentSectionsFromJson(json);

  Map<String, dynamic> toJson() => _$PaymentSectionsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
