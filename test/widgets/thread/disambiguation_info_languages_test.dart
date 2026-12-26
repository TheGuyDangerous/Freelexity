import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/disambiguation_info_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/l10n.dart';

void main() {
  testWidgets('names the clarification and quotes the query in each language', (
    tester,
  ) async {
    final expected = {
      'es': ('Sigla ambigua', 'Búsqueda original: «MIT»'),
      'fr': ('Sigle ambigu', 'Recherche d\'origine\u00A0: «\u00A0MIT\u00A0»'),
      'hi': ('अस्पष्ट संक्षिप्त रूप', 'मूल खोज: "MIT"'),
    };
    for (final MapEntry(key: language, value: (label, original))
        in expected.entries) {
      await tester.pumpWidget(
        localizedApp(
          locale: Locale(language),
          home: const Scaffold(
            body: DisambiguationInfoWidget(
              disambiguationInfo: {
                'wasDisambiguated': true,
                'ambiguityType': 'acronym',
                'originalQuery': 'MIT',
              },
            ),
          ),
        ),
      );

      expect(find.text(label), findsOneWidget, reason: language);
      expect(find.text(original), findsOneWidget, reason: language);
    }
  });
}
