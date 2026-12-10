import 'dart:typed_data';

import 'package:pao_core/pao_core.dart';

/// A field of set-up (C05) that is missing or wrong.
enum SetupProblem {
  /// The live selfie is missing.
  selfie,

  /// A side of the NID is missing.
  card,

  /// The name is too short or too long.
  name,

  /// The date of birth is missing.
  birth,

  /// The NID number has the wrong length.
  nid,

  /// The gender is not chosen.
  gender,

  /// The email does not look like one.
  email,
}

/// Profile set-up (C05): the selfie, the NID card and the details.
class ProfileSetupState {
  /// Creates the state.
  const ProfileSetupState({
    this.selfie,
    this.front,
    this.back,
    this.reading = false,
    this.read,
    this.dateOfBirth,
    this.gender,
    this.problems = const {},
    this.saving = false,
    this.failure,
    this.done = false,
  });

  /// The live selfie.
  final Uint8List? selfie;

  /// The NID front side.
  final Uint8List? front;

  /// The NID back side.
  final Uint8List? back;

  /// The card is being read.
  final bool reading;

  /// What was read from the card, once both sides are in.
  final NidDetails? read;

  /// The date of birth, read or chosen.
  final DateTime? dateOfBirth;

  /// `male` or `female`.
  final String? gender;

  /// What stops saving.
  final Set<SetupProblem> problems;

  /// The profile is being saved.
  final bool saving;

  /// Why saving failed.
  final AppFailure? failure;

  /// Saved; the page moves on to the location step.
  final bool done;

  /// A copy with the given fields changed; problems and failure are cleared.
  ProfileSetupState copyWith({
    Uint8List? selfie,
    Uint8List? front,
    Uint8List? back,
    bool? reading,
    NidDetails? read,
    DateTime? dateOfBirth,
    String? gender,
    Set<SetupProblem> problems = const {},
    bool saving = false,
    AppFailure? failure,
    bool done = false,
  }) => ProfileSetupState(
    selfie: selfie ?? this.selfie,
    front: front ?? this.front,
    back: back ?? this.back,
    reading: reading ?? this.reading,
    read: read ?? this.read,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    gender: gender ?? this.gender,
    problems: problems,
    saving: saving,
    failure: failure,
    done: done,
  );
}
