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
import 'package:pao_customer/features/catering/presentation/catering_labels.dart';
import 'package:pao_customer/shared/booking_draft.dart';
import 'package:pao_customer/shared/formats.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// One caterer (C73): days, reach, minimums and approved menu photos, with
/// the Order button that opens the delivery order form.
class CatererPage extends StatelessWidget {
  /// Creates the page; [query] carries the order draft and the address.
  const CatererPage({
    required this.services,
    required this.providerId,
    required this.query,
    this.repository,
    super.key,
  });

  /// App services.
  final AppServices services;

  /// The caterer.
  final String providerId;

  /// The route's query parameters.
  final Map<String, String> query;

  /// The repository; the API one unless a test passes another.
  final CateringRepository? repository;

  @override
  Widget build(BuildContext context) {
    final draft = BookingDraft.fromQuery(query);
    final repo = repository ?? ApiCateringRepository(services.api);
    return BlocProvider(
      create: (_) => LoadCubit<Caterer>(
        () => repo.caterer(
          providerId: providerId,
          serviceId: draft?.serviceId ?? '',
          addressId: query['address'],
        ),
      ).loading(),
      child: BlocBuilder<LoadCubit<Caterer>, ViewState<Caterer>>(
        builder: (context, state) => Scaffold(
          appBar: PaoAppBar(title: context.t.cateringTitle),
          body: ViewStateView<Caterer>(
            state: state,
            onRetry: context.read<LoadCubit<Caterer>>().load,
            builder: (_, c) => _Profile(caterer: c),
          ),
          bottomNavigationBar: switch ((state, draft)) {
            (ViewData(), final d?) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(PaoSpace.lg),
                child: PaoButton(
                  label: context.t.cateringOrder,
                  onPressed: () => context.push(
                    Uri(
                      path: Routes.book,
                      queryParameters: d.withProvider(providerId).toQuery(),
                    ).toString(),
                  ),
                ),
              ),
            ),
            _ => null,
          },
        ),
      ),
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({required this.caterer});

  final Caterer caterer;

  @override
  Widget build(BuildContext context) {
    final (t, card) = (context.t, caterer.card);
    final muted = TextStyle(color: context.pao.inkMuted);
    return ListView(
      padding: const EdgeInsets.all(PaoSpace.lg),
      children: [
        CatererCardView(card: card, fromPaisa: null, onTap: null),
        Text(
          t.cateringDays(
            daysLabel(card.days, context.lang, t.cateringEveryDay),
          ),
        ),
        Text(t.cateringRadius(context.count(card.radiusKm)), style: muted),
        if (card.office)
          Text(t.cateringMinBoxes(context.count(caterer.minBoxes))),
        if (card.party)
          Text(t.cateringMinGuests(context.count(caterer.minGuests))),
        const SizedBox(height: PaoSpace.lg),
        Text(t.cateringMenu, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: PaoSpace.sm),
        if (caterer.photoUrls.isEmpty)
          Text(t.cateringNoPhotos, style: muted)
        else
          _Photos(urls: caterer.photoUrls),
      ],
    );
  }
}

class _Photos extends StatelessWidget {
  const _Photos({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: PaoSpace.sm,
    crossAxisSpacing: PaoSpace.sm,
    children: [
      for (final url in urls)
        ClipRRect(
          borderRadius: BorderRadius.circular(PaoRadius.sm),
          child: Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => ColoredBox(
              color: context.pao.inkMuted.withValues(alpha: 0.08),
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
    ],
  );
}
