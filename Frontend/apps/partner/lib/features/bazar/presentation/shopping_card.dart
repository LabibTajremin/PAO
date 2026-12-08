import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/features/bazar/domain/shopping_repository.dart';
import 'package:pao_partner/shared/formats.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The customer's Bazar list on a job, with the receipt or the button to
/// add it once shopping has started.
class ShoppingCard extends StatelessWidget {
  /// Creates the card for job [bookingId].
  const ShoppingCard({
    required this.repository,
    required this.bookingId,
    required this.shopping,
    required this.onReceipt,
    super.key,
  });

  /// Where the list comes from.
  final ShoppingRepository repository;

  /// The job.
  final String bookingId;

  /// Whether the job is in progress, so the receipt can be added.
  final bool shopping;

  /// Called after the receipt page closes, to load the new total.
  final VoidCallback onReceipt;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        LoadCubit<ShoppingList>(() => repository.list(bookingId)).loading(),
    child: BlocBuilder<LoadCubit<ShoppingList>, ViewState<ShoppingList>>(
      builder: (context, s) => switch (s) {
        ViewData(:final data) => _Card(
          list: data,
          onAdd: shopping && data.receiptPaisa == null
              ? () async {
                  final cubit = context.read<LoadCubit<ShoppingList>>();
                  await context.push<void>(Routes.job(bookingId, 'receipt'));
                  onReceipt();
                  await cubit.load();
                }
              : null,
        ),
        // The job stays usable without its list.
        _ => const SizedBox.shrink(),
      },
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.list, required this.onAdd});

  final ShoppingList list;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    String money(int paisa) => formatMoney(paisa, locale: context.lang);
    final photo = list.listPhotoUrl;
    final receipt = list.receiptPaisa;
    return PaoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: PaoSpace.xs,
        children: [
          Text(t.bazTitle, style: Theme.of(context).textTheme.titleMedium),
          for (final item in list.items)
            Text('${item.name} · ${item.quantity}'),
          Text(t.bazBudget(money(list.budgetPaisa))),
          if (photo != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(PaoRadius.sm),
              child: Image.network(
                photo,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.broken_image_outlined),
              ),
            ),
          if (receipt != null)
            Text(
              t.bazReceiptDone(money(receipt)),
              style: TextStyle(color: context.pao.successInk),
            ),
          if (onAdd != null)
            PaoButton(
              label: t.bazAddReceipt,
              variant: PaoButtonVariant.outline,
              onPressed: onAdd,
            ),
        ],
      ),
    );
  }
}
