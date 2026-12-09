import 'package:flutter/material.dart';
import 'package:pao_ui/pao_ui.dart';

/// One cell of an [InsightTable]; `alert` paints it in the danger colour.
typedef InsightCell = ({String text, bool alert});

/// A titled card with a plain table: the first column names the row, the
/// others are right-aligned figures.
class InsightTable extends StatelessWidget {
  /// Creates the table.
  const InsightTable({
    required this.title,
    required this.headers,
    required this.rows,
    required this.empty,
    super.key,
  });

  /// Card heading.
  final String title;

  /// Column headings.
  final List<String> headers;

  /// Cells per row, as many as [headers].
  final List<List<InsightCell>> rows;

  /// Shown instead of rows when there are none.
  final String empty;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall!.copyWith(color: context.pao.inkMuted);
    return PaoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: text.titleMedium),
          const SizedBox(height: PaoSpace.md),
          _line([for (final h in headers) (text: h, alert: false)], muted),
          Divider(color: context.pao.hairline),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: PaoSpace.sm),
              child: Text(empty),
            ),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: PaoSpace.xs),
              child: _line(row, text.bodyMedium!, context.pao.dangerInk),
            ),
        ],
      ),
    );
  }

  Widget _line(List<InsightCell> cells, TextStyle style, [Color? alert]) => Row(
    children: [
      for (final (i, c) in cells.indexed)
        Expanded(
          flex: i == 0 ? 2 : 1,
          child: Text(
            c.text,
            textAlign: i == 0 ? TextAlign.start : TextAlign.end,
            style: c.alert ? style.copyWith(color: alert) : style,
          ),
        ),
    ],
  );
}
