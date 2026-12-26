import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';
import '../../helpers/loading_screen_page.dart';
import '../../helpers/plugin_mocks.dart';
import '../../helpers/pump.dart';
import '../../helpers/themed_app.dart';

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

String threadFile(Object contents) {
  final dir = Directory.systemTemp.createTempSync('loading_test');
  addTearDown(() => dir.deleteSync(recursive: true));
  final file = File('${dir.path}/thread.json');
  file.writeAsStringSync(jsonEncode(contents));
  return file.path;
}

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
    final path = threadFile(thread);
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

  testWidgets('searches again when its file is not a JSON object', (
    tester,
  ) async {
    final toastCalls = mockToastChannel();
    final path = threadFile([thread]);
    await tester.pumpWidget(
      themedApp(ThreadLoadingScreen(query: 'jaguar', savedThreadPath: path)),
    );

    await pumpUntil(tester, () => shownToasts(toastCalls).isNotEmpty);
    await finishLoading(tester);

    expect(find.byType(ThreadScreen), findsNothing);
    expect(shownToasts(toastCalls), [
      stringsFor('en').searchMissingApiKey('Brave Search'),
    ]);
  });
}
