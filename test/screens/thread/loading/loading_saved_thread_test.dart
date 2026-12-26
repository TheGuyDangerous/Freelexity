import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/pump.dart';
import '../../../helpers/app/themed_app.dart';
import '../../../helpers/library/thread_file.dart';

const thread = {
  'query': 'jaguar',
  'summary': 'Jaguars are big cats.',
  'searchResults': [
    {'title': 'Jaguar', 'url': 'https://en.wikipedia.org/wiki/Jaguar'},
  ],
  'sections': [
    {'query': 'jaguar', 'summary': 'Jaguars are big cats.'},
  ],
};

void expectThread(WidgetTester tester) {
  final screen = tester.widget<ThreadScreen>(find.byType(ThreadScreen));
  expect(screen.query, 'jaguar');
  expect(screen.summary, 'Jaguars are big cats.');
  expect(screen.searchResults, thread['searchResults']);
  expect(screen.savedSections, thread['sections']);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockTtsChannel();
  });

  testWidgets('opens from its file', (tester) async {
    final path = threadFile(jsonEncode(thread));
    await tester.pumpWidget(
      themedApp(ThreadLoadingScreen(query: 'jaguar', savedThreadPath: path)),
    );

    await pumpUntil(
      tester,
      () => find.byType(ThreadScreen).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();

    expectThread(tester);
  });

  testWidgets('opens from the data it is given', (tester) async {
    await tester.pumpWidget(
      themedApp(
        const ThreadLoadingScreen(query: 'jaguar', savedThreadData: thread),
      ),
    );
    await tester.pumpAndSettle();

    expectThread(tester);
  });
}
