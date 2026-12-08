import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/catering/domain/catering_repository.dart';

/// The caterer search (C72).
class CaterersState {
  /// Creates the state.
  const CaterersState({
    this.context = const ViewLoading(),
    this.type = CateringType.office,
    this.day,
    this.caterers = const ViewLoading(),
  });

  /// The service and the customer's address.
  final ViewState<CateringContext> context;

  /// Office or party.
  final CateringType type;

  /// The day asked for (0 is Sunday); null for any day.
  final int? day;

  /// The caterers found.
  final ViewState<List<CatererCard>> caterers;

  /// A copy with changes; [day] is replaced, not kept, so null clears it.
  CaterersState copyWith({
    required int? day,
    ViewState<CateringContext>? context,
    CateringType? type,
    ViewState<List<CatererCard>>? caterers,
  }) => CaterersState(
    context: context ?? this.context,
    type: type ?? this.type,
    day: day,
    caterers: caterers ?? this.caterers,
  );
}

/// Loads the search context, then caterers for the chosen type and day.
class CaterersCubit extends Cubit<CaterersState> {
  /// Creates the search for [serviceId].
  CaterersCubit(this._repo, this.serviceId) : super(const CaterersState());

  final CateringRepository _repo;

  /// The catering service.
  final String serviceId;

  /// Loads the service and address, then searches.
  Future<void> load() async {
    emit(const CaterersState());
    try {
      final c = await _repo.context(serviceId);
      emit(
        state.copyWith(
          context: ViewData(c),
          type: defaultType(c.service),
          day: null,
        ),
      );
      await _search();
    } on Object catch (e) {
      emit(state.copyWith(context: ViewFailure(AppFailure.from(e)), day: null));
    }
  }

  /// Switches between office and party.
  Future<void> type(CateringType type) async {
    emit(state.copyWith(type: type, day: state.day));
    await _search();
  }

  /// Asks for [day] (0 is Sunday), or any day when null.
  Future<void> day(int? day) async {
    emit(state.copyWith(day: day));
    await _search();
  }

  /// Searches again with the current choices.
  Future<void> retry() => _search();

  Future<void> _search() async {
    final address = switch (state.context) {
      ViewData(:final data) => data.address,
      _ => null,
    };
    if (address == null) return;
    final (type, day) = (state.type, state.day);
    emit(state.copyWith(caterers: const ViewLoading(), day: day));
    try {
      final list = await _repo.caterers(
        serviceId: serviceId,
        type: type,
        addressId: address.id,
        day: day,
      );
      // A newer choice made while this search ran wins.
      if (!isClosed && state.type == type && state.day == day) {
        emit(state.copyWith(caterers: ViewData(list), day: day));
      }
    } on Object catch (e) {
      if (!isClosed && state.type == type && state.day == day) {
        emit(
          state.copyWith(caterers: ViewFailure(AppFailure.from(e)), day: day),
        );
      }
    }
  }
}
