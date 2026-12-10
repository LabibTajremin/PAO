import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/catering/domain/catering_repository.dart';
import 'package:pao_customer/features/catering/presentation/caterers_cubit.dart';
import 'package:pao_customer/features/catering/presentation/catering_labels.dart';

import '../booking/booking_fixtures.dart';
import '../delivery/delivery_fixtures.dart';

class _Repo implements CateringRepository {
  _Repo({this.failContext = false});

  final bool failContext;
  final searches = <Completer<List<CatererCard>>>[];

  @override
  Future<CateringContext> context(String serviceId) async {
    if (failContext) throw Exception('offline');
    return CateringContext(
      service: Service.fromJson(scheduledService()),
      address: Address.fromJson(address('a1', isDefault: true)),
    );
  }

  @override
  Future<List<CatererCard>> caterers({
    required String serviceId,
    required CateringType type,
    required String addressId,
    int? day,
  }) {
    final c = Completer<List<CatererCard>>();
    searches.add(c);
    return c.future;
  }

  @override
  Future<Caterer> caterer({
    required String providerId,
    required String serviceId,
    String? addressId,
  }) => throw UnimplementedError();
}

void main() {
  test('days read in week order, or as every day', () async {
    await initializeDateFormatting('en');
    expect(daysLabel([5, 0, 1], 'en', 'every day'), 'Sun, Mon, Fri');
    expect(daysLabel([0, 1, 2, 3, 4, 5, 6], 'en', 'every day'), 'every day');
  });

  test('a context that cannot load fails the page', () async {
    final cubit = CaterersCubit(_Repo(failContext: true), 's1');
    await cubit.load();
    expect(cubit.state.context, isA<ViewFailure<CateringContext>>());
  });

  test('a failed search can be retried; a stale answer is dropped', () async {
    final repo = _Repo();
    final cubit = CaterersCubit(repo, 's1');
    final loading = cubit.load();
    await Future<void>.delayed(Duration.zero);
    repo.searches.single.completeError(Exception('offline'));
    await loading;
    expect(cubit.state.caterers, isA<ViewFailure<List<CatererCard>>>());

    final stale = cubit.retry();
    final newer = cubit.day(2);
    repo.searches[1].completeError(Exception('late'));
    repo.searches[2].complete([]);
    await (stale, newer).wait;
    expect(cubit.state.caterers, isA<ViewData<List<CatererCard>>>());
    expect(cubit.state.day, 2);
  });
}
