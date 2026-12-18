import 'package:flutter/material.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// The licence types as the A12 table: who issues each, what partners type
/// in, the services that ask for it and a switch that turns it on or off.
class LicenceTypeTable extends StatelessWidget {
  /// Creates the table.
  const LicenceTypeTable({
    required this.types,
    required this.onOpen,
    required this.onToggle,
    super.key,
  });

  /// The rows, by English name.
  final List<LicenceType> types;

  /// Opens a type's form.
  final ValueChanged<LicenceType> onOpen;

  /// Flips a type between on and off.
  final ValueChanged<LicenceType> onToggle;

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
              Text(t.catalogLicence),
              Text(t.licenceTypeIssuedBy),
              Text(t.licenceTypeNumber),
              Text(t.licenceTypeExpiry),
              Text(t.licenceTypeUsedBy),
              Text(t.licenceTypeEnabled),
            ],
          ),
          for (final type in types)
            InkWell(
              onTap: () => onOpen(type),
              child: _Row(cells: _cells(context, type)),
            ),
        ],
      ),
    );
  }

  List<Widget> _cells(BuildContext context, LicenceType type) {
    final t = context.t;
    String yes({required bool asks}) =>
        asks ? t.licenceTypeYes : t.licenceTypeNo;
    final uses = type.usedBy.map((u) => context.local(u.name)).join(', ');
    return [
      Text(context.local(type.name)),
      Text(type.issuedBy == null ? '—' : context.local(type.issuedBy!)),
      Text(yes(asks: type.asksNumber)),
      Text(yes(asks: type.asksExpiry)),
      Text(uses.isEmpty ? t.licenceTypeUnused : uses),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Switch(value: type.active, onChanged: (_) => onToggle(type)),
      ),
    ];
  }
}

/// Column widths shared by the header and every row, as in the A12 frame.
const _flex = [3, 3, 1, 1, 3, 1];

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
