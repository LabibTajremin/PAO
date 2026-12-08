import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/app/routes.dart';
import 'package:pao_customer/app/services.dart';
import 'package:pao_customer/features/catering/data/api_catering_repository.dart';
import 'package:pao_customer/features/catering/domain/catering_repository.dart';
import 'package:pao_customer/features/catering/presentation/caterer_card_view.dart';
import 'package:pao_customer/features/catering/presentation/caterers_cubit.dart';
import 'package:pao_customer/features/catering/presentation/catering_labels.dart';
import 'package:pao_customer/shared/formats.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Caterers for an office lunch or a party near the customer (C72).
class CaterersPage extends StatelessWidget {
  /// Creates the page; [query] carries the order draft on to the caterer.
  const CaterersPage({
    required this.services,
    required this.serviceId,
    required this.query,
    super.key,
  });

  /// App services.
  final AppServices services;

  /// The catering service.
  final String serviceId;

  /// The route's query parameters.
  final Map<String, String> query;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        CaterersCubit(ApiCateringRepository(services.api), serviceId)
          ..load().ignore(),
    child: Scaffold(
      appBar: PaoAppBar(title: context.t.cateringTitle),
      body: BlocBuilder<CaterersCubit, CaterersState>(
        builder: (context, s) => ViewStateView<CateringContext>(
          state: s.context,
          onRetry: context.read<CaterersCubit>().load,
          isEmpty: (c) => c.address == null,
          empty: const _NoAddress(),
          builder: (_, c) => _Search(state: s, context: c, query: query),
        ),
      ),
    ),
  );
}

class _NoAddress extends StatelessWidget {
  const _NoAddress();

  @override
  Widget build(BuildContext context) => PaoEmptyState(
    icon: Icons.add_location_alt_outlined,
    title: context.t.provNoAddressTitle,
    message: context.t.provNoAddressBody,
    action: PaoButton(
      label: context.t.homeAddAddress,
      expand: false,
      onPressed: () async {
        final cubit = context.read<CaterersCubit>();
        await context.push<bool>(Routes.addressNew);
        await cubit.load();
      },
    ),
  );
}

class _Search extends StatelessWidget {
  const _Search({
    required this.state,
    required this.context,
    required this.query,
  });

  final CaterersState state;
  final CateringContext context;
  final Map<String, String> query;

  @override
  Widget build(BuildContext ctx) {
    final cubit = ctx.read<CaterersCubit>();
    final from = fromPrice(context.service);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            PaoSpace.lg,
            PaoSpace.md,
            PaoSpace.lg,
            0,
          ),
          child: SegmentedButton<CateringType>(
            segments: [
              ButtonSegment(
                value: CateringType.office,
                label: Text(ctx.t.cateringOffice),
                icon: const Icon(Icons.business_center_outlined),
              ),
              ButtonSegment(
                value: CateringType.party,
                label: Text(ctx.t.cateringParty),
                icon: const Icon(Icons.celebration_outlined),
              ),
            ],
            selected: {state.type},
            onSelectionChanged: (s) => cubit.type(s.single),
          ),
        ),
        _Days(day: state.day, onDay: cubit.day),
        Expanded(
          child: ViewStateView<List<CatererCard>>(
            state: state.caterers,
            onRetry: cubit.retry,
            isEmpty: (list) => list.isEmpty,
            empty: PaoEmptyState(
              icon: Icons.restaurant_outlined,
              title: ctx.t.cateringEmptyTitle,
              message: ctx.t.cateringEmptyBody,
            ),
            builder: (_, list) => ListView(
              padding: const EdgeInsets.all(PaoSpace.lg),
              children: [
                for (final card in list)
                  CatererCardView(
                    card: card,
                    fromPaisa: from,
                    onTap: () => ctx.push(
                      Uri(
                        path: Routes.catererOf(card.id),
                        queryParameters: {
                          ...query,
                          'service': cubit.serviceId,
                          'address': context.address!.id,
                        },
                      ).toString(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Days extends StatelessWidget {
  const _Days({required this.day, required this.onDay});

  final int? day;
  final ValueChanged<int?> onDay;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(
      horizontal: PaoSpace.lg,
      vertical: PaoSpace.sm,
    ),
    child: Row(
      spacing: PaoSpace.xs,
      children: [
        ChoiceChip(
          label: Text(context.t.cateringAnyDay),
          selected: day == null,
          onSelected: (_) => onDay(null),
        ),
        for (var d = 0; d < 7; d++)
          ChoiceChip(
            label: Text(dayLabel(d, context.lang)),
            selected: day == d,
            onSelected: (_) => onDay(d),
          ),
      ],
    ),
  );
}
