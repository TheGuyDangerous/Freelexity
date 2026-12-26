import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/thread_section_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/thread/thread_page.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockTtsChannel();
  });

  testWidgets('shows every saved section with its questions and images', (
    tester,
  ) async {
    await pumpThread(
      tester,
      const Locale('en'),
      savedSections: [
        {
          'query': 'jaguar',
          'summary': 'Jaguars are big cats.',
          'searchResults': [
            {'title': 'Jaguar', 'url': 'https://en.wikipedia.org/wiki/Jaguar'},
          ],
          'relatedQuestions': ['How fast can a jaguar run?'],
          'images': [
            {
              'url': 'https://img.example/jaguar.jpg',
              'websiteName': 'img.example',
              'favicon': null,
            },
          ],
        },
        {'query': 'How fast can a jaguar run?', 'summary': 'About 80 km/h.'},
      ],
    );

    expect(find.text('jaguar'), findsOneWidget);
    expect(shownRelatedQuestions(tester), ['How fast can a jaguar run?']);
    expect(shownImages(tester), [
      {
        'url': 'https://img.example/jaguar.jpg',
        'websiteName': 'img.example',
        'favicon': null,
      },
    ]);

    final sections = tester
        .widgetList<ThreadSectionWidget>(
          find.byType(ThreadSectionWidget, skipOffstage: false),
        )
        .map((widget) => widget.section);
    expect(sections, hasLength(2));
    expect(sections.last.query, 'How fast can a jaguar run?');
    expect(sections.last.summary, 'About 80 km/h.');
    expect(sections.last.searchResults, isNull);
  });
}
