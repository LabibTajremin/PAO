import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_ui/pao_ui.dart';

import 'support/harness.dart';

PaoBentoTile _tile(
  String title,
  PaoBentoSize size, {
  String? badge,
  String? subtitle,
}) => PaoBentoTile(
  size: size,
  title: title,
  subtitle: subtitle,
  badge: badge,
  art: const Icon(Icons.bolt),
);

void main() {
  for (final dark in [false, true]) {
    testWidgets('bento rows by size, all last (dark: $dark)', (tester) async {
      var all = 0;
      await pumpPao(
        tester,
        Theme(
          data: dark ? PaoTheme.dark() : PaoTheme.light(),
          child: SingleChildScrollView(
            child: PaoBento(
              tiles: [
                _tile(
                  'Electrician',
                  PaoBentoSize.large,
                  badge: 'Promo',
                  subtitle: 'Wiring, fans',
                ),
                _tile('Plumber', PaoBentoSize.large),
                _tile('Cleaning', PaoBentoSize.medium, subtitle: ''),
                _tile('AC', PaoBentoSize.medium),
                for (final s in ['Paint', 'Pest', 'Shift'])
                  _tile(s, PaoBentoSize.small),
              ],
              all: PaoBentoTile(
                size: PaoBentoSize.small,
                title: 'All',
                art: const Icon(Icons.apps),
                onTap: () => all++,
              ),
            ),
          ),
        ),
      );
      expect(find.text('Promo'), findsOneWidget);
      expect(find.text('Wiring, fans'), findsOneWidget);
      final y = tester.getTopLeft(find.text('Shift')).dy;
      expect(tester.getTopLeft(find.text('All')).dy, closeTo(y, 1));
      expect(
        tester.getTopLeft(find.text('Cleaning')).dy,
        greaterThan(tester.getTopLeft(find.text('Plumber')).dy),
      );
      await tester.tap(find.text('All'));
      expect(all, 1);
      final context = tester.element(find.text('All'));
      expect(
        [
          for (final k in ['promo', 'most_booked', 'new', 'custom'])
            paoBadgeLabel(context, k, 'Eid'),
        ],
        ['Promo', 'Most booked', 'NEW', 'Eid'],
      );
    });
  }
}
