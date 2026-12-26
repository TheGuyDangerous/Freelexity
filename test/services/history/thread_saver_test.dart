import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/thread/save_thread.dart';
import '../../helpers/thread/thread_page.dart';

List<Object?> historyQueries(SharedPreferences prefs) => prefs
    .getStringList('search_history')!
    .map((item) => (jsonDecode(item) as Map<String, dynamic>)['query'])
    .toList();

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockTtsChannel();
  });

  testWidgets('saves the thread to a file and moves it out of the history', (
    tester,
  ) async {
    final documents = useDocumentsFolder();
    SharedPreferences.setMockInitialValues({
      'search_history': [
        jsonEncode({'query': 'jaguar', 'timestamp': '2024-12-01T08:00:00.000'}),
        jsonEncode({'query': 'puma', 'timestamp': '2024-12-02T08:00:00.000'}),
      ],
      'saved_threads': [
        jsonEncode({'query': 'jaguar', 'path': '/old/thread.json'}),
      ],
    });
    await pumpThread(tester, const Locale('en'));

    await tapSaveThread(tester);

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs
        .getStringList('saved_threads')!
        .map((item) => jsonDecode(item) as Map<String, dynamic>)
        .toList();
    expect(saved, hasLength(1));
    expect(saved.single['query'], 'jaguar');
    expect(saved.single['isSaved'], isTrue);
    expect(historyQueries(prefs), ['puma']);
    final file = File('${documents.path}/${saved.single['path']}');
    final thread = jsonDecode(
      (await tester.runAsync(file.readAsString))!,
    ) as Map<String, dynamic>;
    expect(thread['query'], 'jaguar');
    expect(thread['summary'], 'Jaguars are big cats.');
    expect(
      (thread['sections'] as List<dynamic>).single,
      containsPair('query', 'jaguar'),
    );
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('saving the thread keeps what the assistant saved meanwhile', (
    tester,
  ) async {
    useDocumentsFolder();
    SharedPreferences.setMockInitialValues({
      'search_history': [
        jsonEncode({'query': 'puma', 'timestamp': '2024-12-02T08:00:00.000'}),
      ],
    });
    await pumpThread(tester, const Locale('en'));
    final history = (await SharedPreferences.getInstance()).getStringList(
      'search_history',
    )!;
    await tester.runAsync(
      () => SharedPreferencesStorePlatform.instance.setValue(
        'StringList',
        'flutter.search_history',
        [
          jsonEncode({
            'query': 'asked the assistant',
            'timestamp': '2024-12-03T08:00:00.000',
          }),
          ...history,
        ],
      ),
    );

    await tapSaveThread(tester);

    final prefs = await SharedPreferences.getInstance();
    expect(historyQueries(prefs), ['asked the assistant', 'puma']);
    await tester.pump(const Duration(seconds: 5));
  });
}
