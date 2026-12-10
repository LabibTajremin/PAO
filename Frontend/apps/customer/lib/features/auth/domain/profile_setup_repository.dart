import 'dart:typed_data';

/// Who the customer is, from the selfie and NID steps of set-up (ADR-0045).
class IdentityDraft {
  /// Creates the draft.
  const IdentityDraft({
    required this.gender,
    required this.dateOfBirth,
    required this.selfie,
    required this.front,
    required this.back,
    this.email = '',
    this.nidNumber = '',
    this.presentAddress = '',
    this.permanentAddress = '',
  });

  /// `male` or `female`.
  final String gender;

  /// The date of birth.
  final DateTime dateOfBirth;

  /// The live selfie, taken with the camera.
  final Uint8List selfie;

  /// The NID front side.
  final Uint8List front;

  /// The NID back side.
  final Uint8List back;

  /// The email; empty when not given.
  final String email;

  /// The NID number; empty when not given.
  final String nidNumber;

  /// Where the customer lives now; empty when not given.
  final String presentAddress;

  /// The address on the NID; empty when not given.
  final String permanentAddress;
}

/// Saves a customer's profile (C-01, C05).
abstract interface class ProfileSetupRepository {
  /// Uploads [photo] and the [identity] photos if given, then saves the
  /// profile.
  Future<void> save({
    required String name,
    required String language,
    Uint8List? photo,
    IdentityDraft? identity,
  });
}

/// Whether [name] fits the profile's 2–80 characters once trimmed.
bool validName(String name) {
  final n = name.trim().runes.length;
  return n >= 2 && n <= 80;
}

/// Whether [email] is empty or looks like an address.
bool validEmail(String email) =>
    email.trim().isEmpty ||
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());

/// Whether [nid] is empty or has 10, 13 or 17 digits.
bool validNid(String nid) =>
    RegExp(r'^(\d{10}|\d{13}|\d{17})?$').hasMatch(nid.replaceAll(' ', ''));
