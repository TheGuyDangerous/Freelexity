import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/route_recorder.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/search/search_start_page.dart';

void main() {
  for (final locale in translatedLocales) {
    testWidgets('shows the tagline and suggestions in ${locale.languageCode}', (
      tester,
    ) async {
      usePhoneSize(tester);
      final strings = stringsFor(locale.languageCode);
      await pumpSearchStart(tester, locale: locale);

      expect(find.text(strings.searchTagline), findsOneWidget);
      expect(find.text(strings.suggestionLoveHormone), findsWidgets);
      expect(find.text(strings.suggestionPagers), findsWidgets);
      expect(find.text(strings.suggestionOpenSource), findsOneWidget);
      expect(find.text('Where knowledge begins'), findsNothing);
      expect(find.text('What is love hormone?'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('searches for the suggestion in the language it is shown in', (
    tester,
  ) async {
    final routes = RouteRecorder();
    mockToastChannel();
    await pumpSearchStart(tester, routes: routes, locale: const Locale('es'));

    await tester.tap(find.text('¿Qué es la hormona del amor?').first);
    await tester.pump();

    final page = routes.pages.single;
    expect((page as ThreadLoadingScreen).query, '¿Qué es la hormona del amor?');

    await tester.pump(const Duration(seconds: 5));
  });
}
