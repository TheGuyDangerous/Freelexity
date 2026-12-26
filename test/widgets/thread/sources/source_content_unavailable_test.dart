import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/thread/sources_page.dart';

void main() {
  for (final (name, stored) in [
    ('now', ''),
    ('in older saved threads', 'Failed to load page: 403'),
  ]) {
    testWidgets(
      'says in the app language when a page could not be read, as stored $name',
      (tester) async {
        usePhoneSize(tester);
        await tester.pumpWidget(
          sources([
            {
              'title': 'Le jaguar',
              'url': 'https://example.com/page',
              'scrapedContent': stored,
            },
          ], locale: const Locale('fr')),
        );
        await openSource(tester, 'example.com');

        expect(
          inSheet('Impossible de charger le texte de cette page.'),
          findsOneWidget,
        );
        expect(find.textContaining('Failed to load page'), findsNothing);
      },
    );
  }
}
