import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_customer/features/booking/presentation/bazar_list_cubit.dart';
import 'package:pao_customer/features/booking/presentation/setup_cubit.dart';
import 'package:pao_customer/shared/formats.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Confirms a Bazar order (C71): the shopper fee now, the receipt on delivery.
class BazarConfirm extends StatelessWidget {
  /// Creates the block for the set-up [state] and the shopper fee [total].
  const BazarConfirm({
    required this.state,
    required this.total,
    required this.note,
    super.key,
  });

  /// The set-up form.
  final SetupState state;

  /// The shopper fee, in paisa.
  final int total;

  /// The note field.
  final TextEditingController note;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<BazarListCubit, BazarListState>(
        builder: (context, list) {
          final input = list.input;
          final budget = list.budgetTaka;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (budget != null && !list.badBudget) ...[
                const SizedBox(height: PaoSpace.md),
                Text(
                  context.t.bazarBillNote(
                    formatMoney(budget * 100, locale: context.lang),
                  ),
                  style: TextStyle(color: context.pao.inkMuted),
                ),
              ],
              const SizedBox(height: PaoSpace.xl),
              PaoButton(
                label: context.t.bookingConfirm(
                  formatMoney(total, locale: context.lang),
                ),
                loading: state.busy,
                onPressed: state.addressId == null || input == null
                    ? null
                    : () => context.read<SetupCubit>().confirm(
                        note.text,
                        list: input,
                      ),
              ),
            ],
          );
        },
      );
}
