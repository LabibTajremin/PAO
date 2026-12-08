import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/shared/formats.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// A Bazar order's list, budget and the shopper's receipt (C71).
class ShoppingListCard extends StatelessWidget {
  /// Creates the card; [load] reads the list.
  const ShoppingListCard({required this.load, super.key});

  /// Reads the list.
  final Future<ShoppingList> Function() load;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LoadCubit<ShoppingList>(load).loading(),
    child: BlocBuilder<LoadCubit<ShoppingList>, ViewState<ShoppingList>>(
      builder: (context, state) => switch (state) {
        ViewData(:final data) => _List(list: data),
        // The booking itself is already on screen; a missing list is quiet.
        _ => const SizedBox.shrink(),
      },
    ),
  );
}

class _List extends StatelessWidget {
  const _List({required this.list});

  final ShoppingList list;

  @override
  Widget build(BuildContext context) {
    String money(int paisa) => formatMoney(paisa, locale: context.lang);
    final receipt = list.receiptPaisa;
    final listPhoto = list.listPhotoUrl;
    final muted = TextStyle(color: context.pao.inkMuted);
    return PaoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.t.bazarCardTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: PaoSpace.sm),
          for (final item in list.items)
            Text('${item.name} · ${item.quantity}'),
          const SizedBox(height: PaoSpace.sm),
          Text(
            context.t.bazarCardBudget(money(list.budgetPaisa)),
            style: muted,
          ),
          if (listPhoto != null) ...[
            _Label(context.t.bazarCardListPhoto),
            _Photos(urls: [listPhoto]),
          ],
          const SizedBox(height: PaoSpace.sm),
          if (receipt == null)
            Text(context.t.bazarCardNoReceipt, style: muted)
          else ...[
            Text(
              context.t.bazarCardReceipt(money(receipt)),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            _Label(context.t.bazarCardReceiptPhotos),
            _Photos(urls: list.receiptPhotoUrls),
          ],
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: PaoSpace.md, bottom: PaoSpace.xs),
    child: Text(text, style: Theme.of(context).textTheme.labelMedium),
  );
}

class _Photos extends StatelessWidget {
  const _Photos({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: PaoSpace.sm,
    runSpacing: PaoSpace.sm,
    children: [
      for (final url in urls)
        ClipRRect(
          borderRadius: BorderRadius.circular(PaoRadius.sm),
          child: Image.network(
            url,
            width: 96,
            height: 96,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.square(
              dimension: 96,
              child: Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
    ],
  );
}
