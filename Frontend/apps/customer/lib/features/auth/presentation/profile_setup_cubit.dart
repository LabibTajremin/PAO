import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/auth/domain/profile_setup_repository.dart';
import 'package:pao_customer/features/auth/presentation/profile_setup_state.dart';

export 'package:pao_customer/features/auth/presentation/profile_setup_state.dart';

/// The typed fields of set-up, as the page's text boxes hold them.
typedef SetupText = ({
  String name,
  String nid,
  String email,
  String present,
  String permanent,
});

/// Collects the selfie and the NID, reads the card and saves the profile.
class ProfileSetupCubit extends Cubit<ProfileSetupState> {
  /// Creates the cubit.
  ProfileSetupCubit(this._repo, this._reader)
    : super(const ProfileSetupState());

  final ProfileSetupRepository _repo;
  final NidReader _reader;

  /// Keeps [bytes] as the live selfie; null (cancelled) changes nothing.
  void selfie(Uint8List? bytes) {
    if (bytes != null) emit(state.copyWith(selfie: bytes));
  }

  /// Keeps [bytes] as one side of the card and reads it once both are in.
  Future<void> side(Uint8List? bytes, {required bool front}) async {
    if (bytes == null) return;
    emit(front ? state.copyWith(front: bytes) : state.copyWith(back: bytes));
    final (f, b) = (state.front, state.back);
    if (f == null || b == null) return;
    emit(state.copyWith(reading: true));
    final read = await _reader.read(f, b);
    emit(
      state.copyWith(reading: false, read: read, dateOfBirth: read.dateOfBirth),
    );
  }

  /// Chooses the date of birth.
  void birth(DateTime date) => emit(state.copyWith(dateOfBirth: date));

  /// Chooses `male` or `female`.
  void gender(String value) => emit(state.copyWith(gender: value));

  /// Saves the profile in [language] when nothing is missing.
  Future<void> save(SetupText text, String language) async {
    final problems = _problems(text);
    if (problems.isNotEmpty) return emit(state.copyWith(problems: problems));
    emit(state.copyWith(saving: true));
    final failure = await attempt(
      () => _repo.save(
        name: text.name,
        language: language,
        identity: IdentityDraft(
          gender: state.gender!,
          dateOfBirth: state.dateOfBirth!,
          selfie: state.selfie!,
          front: state.front!,
          back: state.back!,
          email: text.email,
          nidNumber: text.nid,
          presentAddress: text.present,
          permanentAddress: text.permanent,
        ),
      ),
    );
    emit(state.copyWith(failure: failure, done: failure == null));
  }

  Set<SetupProblem> _problems(SetupText text) => {
    if (state.selfie == null) SetupProblem.selfie,
    if (state.front == null || state.back == null) SetupProblem.card,
    if (!validName(text.name)) SetupProblem.name,
    if (state.dateOfBirth == null) SetupProblem.birth,
    if (!validNid(text.nid)) SetupProblem.nid,
    if (state.gender == null) SetupProblem.gender,
    if (!validEmail(text.email)) SetupProblem.email,
  };
}
