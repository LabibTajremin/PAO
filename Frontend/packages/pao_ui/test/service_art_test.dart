import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_ui/pao_ui.dart';

void main() {
  Widget app(Widget child) => MaterialApp(
    theme: PaoTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );

  test('every painting the keys name is shipped', () {
    final shipped = {
      for (final f in Directory('assets/services').listSync())
        f.uri.pathSegments.last.replaceAll('.webp', ''),
    };
    expect(paoServiceArt.values.toSet(), shipped);
    expect(
      paoIconKeys,
      containsAll(paoServiceArt.keys.toSet()..remove('home-worker')),
    );
    expect(PaoServiceArt.assetFor('chef'), 'assets/services/catering.webp');
    expect(PaoServiceArt.has('wifi'), isFalse);
  });

  testWidgets('a service tile with a painting draws it on a plate', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const PaoIconTile.service(iconKey: 'electrician', size: 56)),
    );
    final art = tester.widget<PaoServiceArt>(find.byType(PaoServiceArt));
    expect((art.iconKey, art.size), ('electrician', 56.0));
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/services/electrician.webp',
    );
    expect(find.byType(PaoServiceIcon), findsNothing);
  });

  testWidgets('an uploaded icon wins over the painting', (tester) async {
    await tester.pumpWidget(
      app(
        const PaoIconTile.service(
          iconKey: 'electrician',
          iconUrl: 'https://cdn.pao.test/bolt.svg',
        ),
      ),
    );
    expect(find.byType(PaoServiceArt), findsNothing);
    expect(find.byType(PaoServiceIcon), findsOneWidget);
  });
}
