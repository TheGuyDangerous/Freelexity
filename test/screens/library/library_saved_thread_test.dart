import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/app/route_recorder.dart';
import '../../helpers/library/library_page.dart';
import '../../helpers/library/saved_thread_file.dart';

void main() {
  setUp(fillLibrary);

  testWidgets('opens a saved thread from its file', (tester) async {
    mockTtsChannel();
    saveThreadFile(
      jsonEncode({
        'query': 'Saved jaguar',
        'summary': 'Jaguars are the largest cats in the Americas.',
        'searchResults': [
          {'title': 'Jaguar', 'url': 'https://en.wikipedia.org/wiki/Jaguar'},
        ],
      }),
    );

    final pages = await openSavedJaguar(tester);

    expect(pages, [isA<ThreadScreen>()]);
    final thread = pages.single as ThreadScreen;
    expect(thread.query, 'Saved jaguar');
    expect(thread.summary, 'Jaguars are the largest cats in the Americas.');
    expect(
      thread.searchResults!.single['url'],
      'https://en.wikipedia.org/wiki/Jaguar',
    );
    expect(thread.savedSections, isNull);

    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('opens a thread saved before iOS moved the app folder', (
    tester,
  ) async {
    mockTtsChannel();
    final dir = Directory.systemTemp.createTempSync('library_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    mockDocumentsFolder(dir.path);
    File('${dir.path}/thread_1.json').writeAsStringSync(
      jsonEncode({
        'query': 'Saved jaguar',
        'summary': 'Jaguars are big cats.',
        'searchResults': <Object>[],
      }),
    );

    for (final path in [
      '/Application/OLD-UUID/Documents/thread_1.json',
      'thread_1.json',
    ]) {
      SharedPreferences.setMockInitialValues({
        'saved_threads': [entry('Saved jaguar', savedTimestamp, path: path)],
      });
      final routes = RouteRecorder();
      await tester.pumpWidget(const SizedBox());
      await pumpLibrary(tester, routes: routes);
      await tester.tap(find.text('Saved jaguar'));
      await waitForPush(tester, routes);

      expect(routes.pages, [isA<ThreadScreen>()], reason: path);
      await tester.pump(const Duration(seconds: 1));
    }
  });
}
