import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n/l10n.dart';
import '../../helpers/library/library_page.dart';

void main() {
  setUp(fillLibrary);

  for (final locale in translatedLocales) {
    testWidgets('shows the history in ${locale.languageCode}', (tester) async {
      usePhoneSize(tester);
      final strings = stringsFor(locale.languageCode);
      await pumpLibrary(tester, locale: locale);

      expect(find.text(strings.libraryTitle), findsOneWidget);
      expect(find.text(strings.libraryClearAll), findsOneWidget);
      expect(find.text(strings.libraryOffline), findsOneWidget);
      expect(find.text('Clear All History'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows the empty library in ${locale.languageCode}', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      final strings = stringsFor(locale.languageCode);
      await pumpLibrary(tester, locale: locale);

      expect(find.text(strings.libraryEmptyTitle), findsOneWidget);
      expect(find.text(strings.libraryEmptyBody), findsOneWidget);
      expect(find.text(strings.libraryStartSearching), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('explains incognito mode in ${locale.languageCode}', (
      tester,
    ) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({'incognitoMode': true});
      final strings = stringsFor(locale.languageCode);
      await pumpLibrary(tester, locale: locale);

      expect(find.text(strings.libraryIncognitoTitle), findsOneWidget);
      expect(find.text(strings.libraryIncognitoHint), findsOneWidget);
      expect(find.text(strings.libraryGoToSettings), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('dates the items in Spanish', (tester) async {
    await pumpLibrary(tester, locale: const Locale('es'));

    expect(find.text('10 dic 2024'), findsOneWidget);
  });
}
