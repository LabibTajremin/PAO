import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/app/services.dart';
import 'package:pao_partner/features/bazar/data/api_shopping_repository.dart';
import 'package:pao_partner/features/bazar/domain/shopping_repository.dart';
import 'package:pao_partner/features/bazar/presentation/receipt_cubit.dart';
import 'package:pao_partner/features/licences/presentation/licence_photos.dart';
import 'package:pao_partner/shared/job_text.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The Bazar receipt: what the shopper paid, with photos of the receipt.
class ReceiptPage extends StatelessWidget {
  /// Creates the page.
  const ReceiptPage({
    required this.services,
    required this.bookingId,
    this.repository,
    super.key,
  });

  /// App services.
  final AppServices services;

  /// The job.
  final String bookingId;

  /// The repository; the API one unless a test passes another.
  final ShoppingRepository? repository;

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? ApiShoppingRepository(services.api);
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              LoadCubit<ShoppingList>(() => repo.list(bookingId)).loading(),
        ),
        BlocProvider(create: (_) => ReceiptCubit(repo, bookingId)),
      ],
      child: BlocListener<ReceiptCubit, ReceiptState>(
        listenWhen: (a, b) => b.done && !a.done,
        listener: (context, _) => context.leave(Routes.job(bookingId, 'live')),
        child: Scaffold(
          appBar: PaoAppBar(title: context.t.bazReceiptTitle),
          body: BlocBuilder<LoadCubit<ShoppingList>, ViewState<ShoppingList>>(
            builder: (context, s) => ViewStateView<ShoppingList>(
              state: s,
              onRetry: context.read<LoadCubit<ShoppingList>>().load,
              builder: (_, list) =>
                  _Form(budget: list.budgetPaisa, services: services),
            ),
          ),
        ),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({required this.budget, required this.services});

  final int budget;
  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final (t, cubit) = (context.t, context.read<ReceiptCubit>());
    final money = formatMoney(budget, locale: context.lang);
    return BlocBuilder<ReceiptCubit, ReceiptState>(
      builder: (context, s) => ListView(
        padding: const EdgeInsets.all(PaoSpace.lg),
        children: [
          Text(t.bazBudget(money)),
          const SizedBox(height: PaoSpace.md),
          PaoTextField(
            label: t.bazAmount,
            prefix: '৳',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            error: s.badAmount(budget) ? t.bazBadAmount(money) : null,
            onChanged: cubit.amount,
          ),
          const SizedBox(height: PaoSpace.lg),
          Text(t.bazPhotos, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: PaoSpace.sm),
          LicencePhotos(
            photos: s.photos,
            onCamera: () async =>
                await cubit.add(await services.photos.capture()),
            onGallery: () async =>
                await cubit.add(await services.photos.pick()),
            onRemove: cubit.remove,
            onRetry: cubit.retry,
          ),
          if (s.failure != null)
            Text(
              context.failureText(s.failure)!,
              style: TextStyle(color: context.pao.dangerInk),
            ),
          const SizedBox(height: PaoSpace.lg),
          PaoButton(
            label: t.bazSave,
            loading: s.saving,
            onPressed: s.input(budget) == null
                ? null
                : () => cubit.save(budget),
          ),
        ],
      ),
    );
  }
}
