import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';

import '../../helpers/library_page.dart';
import '../../helpers/plugin_mocks.dart';
import '../../helpers/saved_thread_file.dart';

void main() {
  setUp(fillLibrary);

  testWidgets('opens every section of a saved thread', (tester) async {
    mockTtsChannel();
    final sections = [
      {
        'query': 'Saved jaguar',
        'summary': 'Jaguars are big cats.',
        'searchResults': [
          {'title': 'Jaguar', 'url': 'https://en.wikipedia.org/wiki/Jaguar'},
        ],
        'relatedQuestions': ['How fast is a jaguar?'],
        'images': [
          {
            'url': 'https://img.example/jaguar.jpg',
            'websiteName': 'img.example',
            'favicon': null,
          },
        ],
      },
      {'query': 'How fast is a jaguar?', 'summary': 'About 80 km/h.'},
    ];
    await saveThreadFile(
      tester,
      jsonEncode({
        'query': 'Saved jaguar',
        'summary': 'Jaguars are big cats.',
        'searchResults': [
          {'title': 'Jaguar', 'url': 'https://en.wikipedia.org/wiki/Jaguar'},
        ],
        'sections': sections,
      }),
    );

    final pages = await openSavedJaguar(tester);

    final thread = pages.single as ThreadScreen;
    expect(thread.query, 'Saved jaguar');
    expect(thread.savedSections, sections);
    expect(thread.savedSections, isA<List<Map<String, dynamic>>>());

    await tester.pump(const Duration(seconds: 1));
  });
}
