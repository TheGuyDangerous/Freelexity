import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/disambiguation_info_widget.dart';

import '../../helpers/l10n.dart';

Widget info(Map<String, dynamic> data) {
  return MaterialApp(
    home: Scaffold(body: DisambiguationInfoWidget(disambiguationInfo: data)),
  );
}

void main() {
  testWidgets('renders nothing for a query that was not disambiguated', (
    tester,
  ) async {
    for (final data in <Map<String, dynamic>>[
      {},
      {'wasDisambiguated': false, 'ambiguityType': 'acronym'},
      {'wasDisambiguated': 'yes', 'ambiguityType': 'acronym'},
    ]) {
      await tester.pumpWidget(info(data));

      expect(find.byType(Icon), findsNothing, reason: '$data');
      expect(find.byType(Text), findsNothing, reason: '$data');
    }
  });

  testWidgets('labels each ambiguity type with its own text and icon', (
    tester,
  ) async {
    const expectations = {
      'named_entity': ('Name Ambiguity', Icons.person_outline),
      'terminology': ('Vague Terminology', Icons.text_fields),
      'acronym': ('Ambiguous Acronym', Icons.short_text),
      'homonym': ('Multiple Meanings', Icons.double_arrow),
      'missing_context': ('Missing Context', Icons.visibility_off),
      'product_variant': ('Query Clarified', Icons.help_outline),
    };

    for (final MapEntry(key: type, value: (label, icon))
        in expectations.entries) {
      await tester.pumpWidget(
        info({'wasDisambiguated': true, 'ambiguityType': type}),
      );

      expect(find.text(label), findsOneWidget, reason: type);
      expect(find.byIcon(icon), findsOneWidget, reason: type);
    }
  });

  testWidgets('falls back to a generic label when the type is missing', (
    tester,
  ) async {
    await tester.pumpWidget(info({'wasDisambiguated': true}));

    expect(find.text('Query Clarified'), findsOneWidget);
    expect(find.byIcon(Icons.help_outline), findsOneWidget);
  });

  testWidgets('quotes the original query when there is one', (tester) async {
    await tester.pumpWidget(
      info({
        'wasDisambiguated': true,
        'ambiguityType': 'acronym',
        'originalQuery': 'MIT ranking',
      }),
    );

    expect(find.text('Original query: "MIT ranking"'), findsOneWidget);

    await tester.pumpWidget(
      info({
        'wasDisambiguated': true,
        'ambiguityType': 'acronym',
        'originalQuery': '',
      }),
    );

    expect(find.textContaining('Original query'), findsNothing);
  });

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
