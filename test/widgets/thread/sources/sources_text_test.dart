import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thread/sources_page.dart';

void main() {
  testWidgets('shows the sources and the details sheet in Spanish', (
    tester,
  ) async {
    await tester.pumpWidget(
      sources([
        {'url': 'https://example.com/page'},
      ], locale: const Locale('es')),
    );
    expect(find.text('Fuentes'), findsOneWidget);

    await openSource(tester, 'example.com', title: 'Fuentes');

    expect(find.text('Sin título'), findsOneWidget);
    expect(find.text('Visitar sitio web'), findsOneWidget);
  });

  testWidgets('keeps page titles and text in other scripts and accents', (
    tester,
  ) async {
    await tester.pumpWidget(
      sources([
        {
          'title': 'भारत का  इतिहास\u200B',
          'url': 'https://hi.wikipedia.org/wiki/x',
          'scrapedContent': 'Les élèves\u0007 étudient.',
        },
      ]),
    );
    await openSource(tester, 'hi.wikipedia.org');

    expect(inSheet('भारत का इतिहास'), findsOneWidget);
    expect(inSheet('Les élèves étudient.'), findsOneWidget);
  });
}
