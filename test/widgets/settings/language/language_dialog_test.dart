import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/settings/language_settings_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => L10n.current = L10n.fallback);

  testWidgets('lists the system default and each language by its own name', (
    tester,
  ) async {
    await pumpLanguageTile(tester, chosen: const Locale('fr'));
    await openLanguageDialog(tester);

    expect(find.text('Choisir la langue'), findsOneWidget);
    expect(find.text('Langue du système'), findsOneWidget);
    for (final name in ['English', 'Español', 'Français', 'हिन्दी']) {
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(name),
        ),
        findsOneWidget,
        reason: name,
      );
    }
    final french = tester.widget<RadioGroup<String>>(
      find.byType(RadioGroup<String>),
    );
    expect(french.groupValue, 'fr');
  });

  testWidgets('closing the dialog keeps the language', (tester) async {
    final provider = await pumpLanguageTile(tester, chosen: const Locale('fr'));
    await openLanguageDialog(tester);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(provider.locale, const Locale('fr'));
  });

  for (final locale in translatedLocales) {
    testWidgets('fits a small phone in ${locale.languageCode}', (tester) async {
      usePhoneSize(tester);
      await pumpLanguageTile(tester, chosen: locale);
      await openLanguageDialog(tester);

      expect(
        find.text(stringsFor(locale.languageCode).settingsLanguageTitle),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
