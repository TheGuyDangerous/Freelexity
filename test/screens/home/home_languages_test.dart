import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/home/home_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/home/home_screen_page.dart';
import '../../helpers/l10n/l10n.dart';

void main() {
  for (final locale in translatedLocales) {
    testWidgets('the navigation bar is in ${locale.languageCode}', (
      tester,
    ) async {
      final page = HomeScreenPage(tester);
      final strings = stringsFor(locale.languageCode);
      Finder tab(String label) => find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      );

      await page.open(localizedApp(locale: locale, home: const HomeScreen()));

      expect(tab(strings.navSearch), findsOneWidget);
      expect(tab(strings.navLibrary), findsOneWidget);
      expect(tab(strings.navSettings), findsOneWidget);
      expect(tab('Library'), findsNothing);

      await tester.tap(tab(strings.navLibrary));
      await page.pumpFrames();
      expect(find.byType(TextField), findsNothing);
      await page.close();
    });
  }
}
