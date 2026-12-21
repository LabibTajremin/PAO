import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/catalog/presentation/catalog_labels.dart';
import 'package:pao_admin/features/orders/order_labels.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_admin/shared/ops/formats.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// Scheduled orders as the A10 table: order, service, customer, merchant,
/// delivery pattern and status; a row opens the order.
class OrderTable extends StatelessWidget {
  /// Creates the table.
  const OrderTable({required this.orders, super.key});

  /// Newest first.
  final List<Subscription> orders;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return PaoCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _Row(
            header: true,
            cells: [
              Text(t.ordersOrder),
              Text(t.ordersService),
              Text(t.ordersCustomer),
              Text(t.ordersMerchant),
              Text(t.ordersPattern),
              Text(t.ordersStatus),
            ],
          ),
          for (final o in orders)
            InkWell(
              onTap: () => context.go(Routes.detail(Routes.orders, o.id)),
              child: _Row(cells: _cells(context, o)),
            ),
        ],
      ),
    );
  }

  // A missing or blank name shows a dash rather than an empty cell.
  static String _name(String? name) =>
      name == null || name.trim().isEmpty ? '—' : name;

  List<Widget> _cells(BuildContext context, Subscription o) {
    final (status, tone) = subscriptionStatus(context.t, o.status);
    return [
      Text(o.number),
      Text(context.local(o.serviceName)),
      Text(_name(o.customer?.name)),
      Text(_name(o.provider?.name)),
      Text(patternLabel(context.t, o.pattern)),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: PaoBadge(label: status, tone: tone),
      ),
    ];
  }
}

/// Column widths shared by the header and every row, as in the A10 frame.
const _flex = [2, 2, 2, 2, 2, 2];

class _Row extends StatelessWidget {
  const _Row({required this.cells, this.header = false});

  final List<Widget> cells;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final pao = context.pao;
    final style = header
        ? Theme.of(context).textTheme.labelMedium!.copyWith(color: pao.inkMuted)
        : Theme.of(context).textTheme.bodyMedium!;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: PaoSpace.lg,
        vertical: PaoSpace.md,
      ),
      decoration: BoxDecoration(
        color: header ? pao.well : null,
        border: Border(bottom: BorderSide(color: pao.hairline)),
      ),
      child: DefaultTextStyle(
        style: style,
        child: Row(
          children: [
            for (var i = 0; i < cells.length; i++)
              Expanded(flex: _flex[i], child: cells[i]),
          ],
        ),
      ),
    );
  }
}
