import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/features/catering/domain/catering_repository.dart';

/// The caterer setup form (M38).
class SetupState {
  /// Creates the state.
  const SetupState({
    this.view = const ViewLoading(),
    this.office = true,
    this.party = false,
    this.days = const {},
    this.radiusKm = 5,
    this.minBoxes,
    this.minGuests,
    this.saving = false,
    this.saved = false,
    this.failure,
  });

  /// The setup as last loaded or saved.
  final ViewState<CatererSetup> view;

  /// Takes office lunch orders.
  final bool office;

  /// Takes party orders.
  final bool party;

  /// Cooking days (0 is Sunday).
  final Set<int> days;

  /// How far the caterer delivers.
  final int radiusKm;

  /// The smallest office order, in boxes; null when not a number.
  final int? minBoxes;

  /// The smallest party, in guests; null when not a number.
  final int? minGuests;

  /// Whether a save is in flight.
  final bool saving;

  /// Whether the last save went through.
  final bool saved;

  /// Why the last save failed.
  final AppFailure? failure;

  /// Whether the box minimum is out of range (1–1000).
  bool get badBoxes => !_within(minBoxes, 1000);

  /// Whether the guest minimum is out of range (1–2000).
  bool get badGuests => !_within(minGuests, 2000);

  /// The input to send, or null while the form is incomplete.
  CatererSetupInput? get input {
    if (!(office || party) || days.isEmpty || badBoxes || badGuests) {
      return null;
    }
    return CatererSetupInput(
      office: office,
      party: party,
      days: days,
      radiusKm: radiusKm,
      minBoxes: minBoxes!,
      minGuests: minGuests!,
    );
  }

  static bool _within(int? n, int max) => n != null && n >= 1 && n <= max;

  SetupState _with({
    ViewState<CatererSetup>? view,
    bool? office,
    bool? party,
    Set<int>? days,
    int? radiusKm,
    int? Function()? minBoxes,
    int? Function()? minGuests,
    bool saving = false,
    bool saved = false,
    AppFailure? failure,
  }) => SetupState(
    view: view ?? this.view,
    office: office ?? this.office,
    party: party ?? this.party,
    days: days ?? this.days,
    radiusKm: radiusKm ?? this.radiusKm,
    minBoxes: minBoxes == null ? this.minBoxes : minBoxes(),
    minGuests: minGuests == null ? this.minGuests : minGuests(),
    saving: saving,
    saved: saved,
    failure: failure,
  );

  SetupState _from(CatererSetup s) => _with(
    view: ViewData(s),
    office: s.office,
    party: s.party,
    days: {...s.days},
    radiusKm: s.radiusKm,
    minBoxes: () => s.minBoxes,
    minGuests: () => s.minGuests,
  );
}

/// Loads, edits and saves the caterer setup.
class SetupCubit extends Cubit<SetupState> {
  /// Creates the cubit.
  SetupCubit(this._repo) : super(const SetupState());

  final CateringRepository _repo;

  /// Loads the setup.
  Future<void> load() async {
    emit(const SetupState());
    try {
      emit(state._from(await _repo.setup()));
    } on Object catch (e) {
      emit(state._with(view: ViewFailure(AppFailure.from(e))));
    }
  }

  /// Turns office orders on or off.
  void office({required bool on}) => emit(state._with(office: on));

  /// Turns party orders on or off.
  void party({required bool on}) => emit(state._with(party: on));

  /// Adds or removes cooking day [day].
  void day(int day) => emit(
    state._with(
      days: state.days.contains(day)
          ? ({...state.days}..remove(day))
          : {...state.days, day},
    ),
  );

  /// Sets the delivery radius.
  void radius(double km) => emit(state._with(radiusKm: km.round()));

  /// Sets the box minimum from typed [text].
  void boxes(String text) =>
      emit(state._with(minBoxes: () => int.tryParse(text.trim())));

  /// Sets the guest minimum from typed [text].
  void guests(String text) =>
      emit(state._with(minGuests: () => int.tryParse(text.trim())));

  /// Saves the form when it is complete.
  Future<void> save() async {
    final input = state.input;
    if (input == null) return;
    emit(state._with(saving: true));
    try {
      emit(state._from(await _repo.save(input))._with(saved: true));
    } on Object catch (e) {
      emit(state._with(failure: AppFailure.from(e)));
    }
  }
}
