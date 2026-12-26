import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:freelexity/services/llm/summary_cache.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n/l10n.dart';

void main() {
  testWidgets('Clear All History also forgets cached summaries', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'search_history': [
        jsonEncode({
          'query': 'what is dart',
          'summary': 'Dart is a language.',
          'timestamp': '2026-12-20T10:00:00.000',
        }),
      ],
    });
    final key = SummaryCache.keyFor(
      providerId: 'server:test',
      query: 'what is dart',
      content: 'page',
    );
    await tester.runAsync(() => SummaryCache().put(key, 'Dart is a language.'));

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: localizedApp(home: const LibraryScreen()),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Clear All History'));
    await tester.pump();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('search_history'), isEmpty);
    expect(await tester.runAsync(() => SummaryCache().get(key)), isNull);
  });
}
