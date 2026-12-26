import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/library/history_list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'route_recorder.dart';

const savedTimestamp = '2024-12-10T10:00:00.000';

String entry(String query, String timestamp, {String? path}) {
  return jsonEncode({
    'query': query,
    'summary': 'Summary of $query',
    'timestamp': timestamp,
    'path': ?path,
  });
}

void fillLibrary() {
  SharedPreferences.setMockInitialValues({
    'saved_threads': [
      entry('Saved jaguar', savedTimestamp, path: '/missing/thread.json'),
    ],
    'search_history': [
      entry('Older search', '2024-12-01T08:00:00.000'),
      'not json',
      entry('Newest search', '2024-12-11T08:00:00.000'),
      entry('Saved jaguar', savedTimestamp),
    ],
  });
}

Future<void> pumpLibrary(
  WidgetTester tester, {
  RouteRecorder? routes,
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: L10n.delegates,
        supportedLocales: L10n.supportedLocales,
        builder: L10n.sync,
        home: const LibraryScreen(),
        navigatorObservers: [?routes],
      ),
    ),
  );
  await tester.pump();
}

List<String> shownQueries(WidgetTester tester) {
  final list = tester.widget<HistoryList>(find.byType(HistoryList));
  return list.searchHistory.map((item) => item['query'] as String).toList();
}

Future<List<String>> storedQueries(String key) async {
  final prefs = await SharedPreferences.getInstance();
  return (prefs.getStringList(key) ?? [])
      .map(
        (item) => (jsonDecode(item) as Map<String, dynamic>)['query'] as String,
      )
      .toList();
}
