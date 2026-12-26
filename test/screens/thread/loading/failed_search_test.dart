import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:freelexity/services/search/shared_search_state.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';

void main() {
  late List<MethodCall> toasts;

  setUp(() {
    SharedPreferences.setMockInitialValues(chosenModel);
    toasts = mockToastChannel();
    sharedGoogleSearch = offlineGoogle();
    mockTtsChannel();
  });

  Future<void> startSearch(
    WidgetTester tester, [
    SearchService? service,
  ]) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const MaterialApp(home: Scaffold(body: Text('home'))),
      ),
    );
    unawaited(
      Navigator.of(tester.element(find.text('home'))).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              ThreadLoadingScreen(query: 'jaguar', searchService: service),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('a failed search goes back to the home screen, not further', (
    tester,
  ) async {
    await startSearch(tester);
    await tester.pumpAndSettle();

    expect(find.byType(ThreadLoadingScreen), findsNothing);
    expect(find.text('home'), findsOneWidget);
    final shown = toasts.where((call) => call.method == 'showToast');
    expect(shown, hasLength(1));
    expect((shown.single.arguments as Map)['time'], greaterThanOrEqualTo(3));
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a search that ends while its screen closes changes nothing', (
    tester,
  ) async {
    for (final failed in [true, false]) {
      final service = FakeSearchService();
      await startSearch(tester, service);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(ThreadLoadingScreen), findsOneWidget);
      failed ? service.fail('jaguar') : service.answer('jaguar');
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
      expect(find.byType(ThreadScreen), findsNothing);
    }
  });
}
