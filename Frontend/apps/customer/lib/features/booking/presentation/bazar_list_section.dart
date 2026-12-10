import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/booking/presentation/bazar_list_cubit.dart';
import 'package:pao_customer/features/booking/presentation/bazar_photo.dart';
import 'package:pao_customer/features/booking/presentation/setup_sections.dart';
import 'package:pao_customer/shared/formats.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The Bazar list on the set-up form (C71): items, budget and a photo.
class BazarListSection extends StatefulWidget {
  /// Creates the section; [photos] takes the list photo.
  const BazarListSection({required this.photos, super.key});

  /// Camera and gallery.
  final PhotoSource photos;

  @override
  State<BazarListSection> createState() => _BazarListSectionState();
}

class _BazarListSectionState extends State<BazarListSection> {
  final _name = TextEditingController();
  final _quantity = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    super.dispose();
  }

  void _add() {
    if (!context.read<BazarListCubit>().add(_name.text, _quantity.text)) return;
    _name.clear();
    _quantity.clear();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<BazarListCubit, BazarListState>(
        builder: (context, s) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(context.t.bazarListTitle),
            Text(
              context.t.bazarListHint,
              style: TextStyle(color: context.pao.inkMuted),
            ),
            const SizedBox(height: PaoSpace.md),
            ..._items(context, s),
            const SizedBox(height: PaoSpace.sm),
            _addRow(context, s),
            const SizedBox(height: PaoSpace.lg),
            _budget(context, s),
            const SizedBox(height: PaoSpace.lg),
            BazarPhoto(state: s, photos: widget.photos),
          ],
        ),
      );

  List<Widget> _items(BuildContext context, BazarListState s) => [
    Text(
      s.items.isEmpty
          ? context.t.bazarEmpty
          : context.t.bazarCount(
              context.count(s.items.length),
              context.count(BazarListCubit.maxItems),
            ),
      style: Theme.of(context).textTheme.labelMedium,
    ),
    for (final (i, item) in s.items.indexed)
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.shopping_basket_outlined),
        title: Text(item.name),
        subtitle: Text(item.quantity),
        trailing: IconButton(
          tooltip: context.t.bazarRemove(item.name),
          icon: const Icon(Icons.close),
          onPressed: () => context.read<BazarListCubit>().remove(i),
        ),
      ),
  ];

  Widget _addRow(BuildContext context, BazarListState s) {
    final full = s.items.length >= BazarListCubit.maxItems;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 3,
          child: PaoTextField(
            label: context.t.bazarItemLabel,
            hint: context.t.bazarItemHint,
            controller: _name,
            inputFormatters: [LengthLimitingTextInputFormatter(60)],
          ),
        ),
        const SizedBox(width: PaoSpace.sm),
        Expanded(
          flex: 2,
          child: PaoTextField(
            label: context.t.bazarQtyLabel,
            hint: context.t.bazarQtyHint,
            controller: _quantity,
            inputFormatters: [LengthLimitingTextInputFormatter(20)],
          ),
        ),
        const SizedBox(width: PaoSpace.sm),
        IconButton.filled(
          tooltip: context.t.bazarAdd,
          icon: const Icon(Icons.add),
          onPressed: full ? null : _add,
        ),
      ],
    );
  }

  Widget _budget(BuildContext context, BazarListState s) {
    String taka(int t) => formatMoney(t * 100, locale: context.lang);
    final (min, max) = (
      taka(BazarListCubit.minBudget),
      taka(BazarListCubit.maxBudget),
    );
    return PaoTextField(
      label: context.t.bazarBudgetLabel,
      hint: context.t.bazarBudgetHelp(min, max),
      prefix: '৳ ',
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      error: s.badBudget ? context.t.bazarBudgetInvalid(min, max) : null,
      onChanged: context.read<BazarListCubit>().budget,
    );
  }
}
