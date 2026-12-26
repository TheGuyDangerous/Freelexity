import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/services/search/shared_search_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/toast_texts.dart';
import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/loading_screen_page.dart';

void main() {
  late List<MethodCall> toastCalls;

  setUp(() {
    SharedPreferences.setMockInitialValues(chosenModel);
    toastCalls = mockToastChannel();
    sharedGoogleSearch = offlineGoogle();
  });
  tearDown(() => L10n.current = L10n.fallback);

  for (final locale in translatedLocales) {
    testWidgets('says it is searching in ${locale.languageCode}', (
      tester,
    ) async {
      final strings = stringsFor(locale.languageCode);
      await tester.pumpWidget(
        localizedApp(
          locale: locale,
          home: const ThreadLoadingScreen(query: 'jaguar'),
        ),
      );

      expect(find.text(strings.threadSearching), findsOneWidget);
      expect(find.text('Searching...'), findsNothing);
      await finishLoading(tester);
    });
  }

  testWidgets('without a connection it says why and closes', (tester) async {
    await openLoadingScreen(tester, const Locale('es'));
    await finishLoading(tester);

    expect(find.text('home'), findsOneWidget);
    expect(toastTexts(toastCalls), [
      stringsFor('es').searchUnreachable('Google'),
    ]);
  });
}
