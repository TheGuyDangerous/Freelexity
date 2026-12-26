import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/thread/loading_screen_page.dart';
import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/toast_texts.dart';

void main() {
  late List<MethodCall> toastCalls;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    toastCalls = mockToastChannel();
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

  testWidgets('without API keys it says why in the app language and closes', (
    tester,
  ) async {
    await openLoadingScreen(tester, const Locale('es'));
    await finishLoading(tester);

    expect(find.text('home'), findsOneWidget);
    expect(toastTexts(toastCalls), [
      stringsFor('es').searchMissingApiKey('Brave Search'),
    ]);
  });

  testWidgets('names a saved thread while it opens', (tester) async {
    await openLoadingScreen(
      tester,
      const Locale('fr'),
      savedThreadPath: '/missing.json',
    );

    expect(find.text('Ouverture du fil enregistré'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('shows no search steps while a saved thread opens', (
    tester,
  ) async {
    await openLoadingScreen(
      tester,
      const Locale('en'),
      savedThreadPath: '/missing.json',
    );

    expect(find.byKey(const Key('searchStage')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
