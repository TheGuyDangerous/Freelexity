import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';
import '../../helpers/settings_page.dart';

void main() {
  for (final locale in translatedLocales) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final strings = stringsFor(locale.languageCode);
      await pumpSettings(tester, locale: locale);
      tester.view.physicalSize = const Size(1080, 12000);
      tester.view.devicePixelRatio = 3;
      await tester.pumpAndSettle();

      expect(find.text(strings.settingsTitle), findsOneWidget);
      expect(find.text(strings.settingsApiKeysSection), findsOneWidget);
      expect(find.text(strings.settingsBraveApiKey), findsOneWidget);
      expect(find.text(strings.settingsSearchProvider), findsOneWidget);
      expect(find.text(strings.settingsIncognito), findsOneWidget);
      expect(find.text(strings.settingsWhisper), findsOneWidget);
      expect(find.text(strings.settingsDarkMode), findsOneWidget);
      expect(find.text(strings.settingsAmbiguityThreshold), findsOneWidget);
      expect(find.text(strings.settingsAboutApp('Freelexity')), findsOneWidget);
      expect(find.text('API Keys'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('validates and reports in Spanish', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpSettings(tester, locale: const Locale('es'));
    await tester.tap(find.text('Google'));
    await tester.pumpAndSettle();
    expect(find.text('Tienes cambios sin guardar'), findsOneWidget);
    expect(
      find.text(stringsFor('es').settingsSwitchedToGoogle),
      findsOneWidget,
    );
    await tester.tap(find.text('Validar y guardar'));
    await tester.pumpAndSettle();

    expect(snackBarTexts(tester), ['La clave de API de Groq no es válida']);
  });
}
