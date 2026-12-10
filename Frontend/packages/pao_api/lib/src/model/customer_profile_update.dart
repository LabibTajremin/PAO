//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:pao_api/src/model/customer_gender.dart';
import 'package:pao_api/src/model/language.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:equatable/src/equatable_utils.dart';

part 'customer_profile_update.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerProfileUpdate {
  /// Returns a new [CustomerProfileUpdate] instance.
  CustomerProfileUpdate({
    required this.name,

    this.photoMediaId,

    required this.language,

    this.gender,

    this.dateOfBirth,

    this.email,

    this.presentAddress,

    this.permanentAddress,

    this.nidNumber,

    this.selfieMediaId,

    this.nidFrontMediaId,

    this.nidBackMediaId,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  /// A confirmed upload with purpose `avatar`.
  @JsonKey(name: r'photoMediaId', required: false, includeIfNull: false)
  final String? photoMediaId;

  @JsonKey(name: r'language', required: true, includeIfNull: false)
  final Language language;

  @JsonKey(name: r'gender', required: false, includeIfNull: false)
  final CustomerGender? gender;

  /// Absent keeps the stored date.
  @JsonKey(name: r'dateOfBirth', required: false, includeIfNull: false)
  final String? dateOfBirth;

  /// Absent keeps the stored email; empty clears it.
  @JsonKey(name: r'email', required: false, includeIfNull: false)
  final String? email;

  /// Where the customer lives now (item 32). Absent keeps it; empty clears it.
  @JsonKey(name: r'presentAddress', required: false, includeIfNull: false)
  final String? presentAddress;

  /// The address on the NID card, read from its back. Absent keeps it; empty clears it.
  @JsonKey(name: r'permanentAddress', required: false, includeIfNull: false)
  final String? permanentAddress;

  /// Stored encrypted and never returned (ADR-0045). Absent keeps the stored number; empty clears it.
  @JsonKey(name: r'nidNumber', required: false, includeIfNull: false)
  final String? nidNumber;

  /// A confirmed upload with purpose `selfie`, taken with the camera (C05b).
  @JsonKey(name: r'selfieMediaId', required: false, includeIfNull: false)
  final String? selfieMediaId;

  /// A confirmed upload with purpose `nid_front`.
  @JsonKey(name: r'nidFrontMediaId', required: false, includeIfNull: false)
  final String? nidFrontMediaId;

  /// A confirmed upload with purpose `nid_back`.
  @JsonKey(name: r'nidBackMediaId', required: false, includeIfNull: false)
  final String? nidBackMediaId;

  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CustomerProfileUpdate &&
            runtimeType == other.runtimeType &&
            equals(
              [
                name,
                photoMediaId,
                language,
                gender,
                dateOfBirth,
                email,
                presentAddress,
                permanentAddress,
                nidNumber,
                selfieMediaId,
                nidFrontMediaId,
                nidBackMediaId,
              ],
              [
                other.name,
                other.photoMediaId,
                other.language,
                other.gender,
                other.dateOfBirth,
                other.email,
                other.presentAddress,
                other.permanentAddress,
                other.nidNumber,
                other.selfieMediaId,
                other.nidFrontMediaId,
                other.nidBackMediaId,
              ],
            );
  }

  @override
  int get hashCode =>
      runtimeType.hashCode ^
      mapPropsToHashCode([
        name,
        photoMediaId,
        language,
        gender,
        dateOfBirth,
        email,
        presentAddress,
        permanentAddress,
        nidNumber,
        selfieMediaId,
        nidFrontMediaId,
        nidBackMediaId,
      ]);

  factory CustomerProfileUpdate.fromJson(Map<String, dynamic> json) =>
      _$CustomerProfileUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerProfileUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
