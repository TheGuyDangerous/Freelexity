import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/settings/summarization_settings_page.dart';

void main() {
  late SummarizationSettingsPage page;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    page = SummarizationSettingsPage();
  });

  tearDown(() => page.dispose());

  for (final locale in translatedLocales) {
    testWidgets('explains every provider in ${locale.languageCode}', (
      tester,
    ) async {
      usePhoneSize(tester);
      tester.view.physicalSize = const Size(1080, 3000);
      final strings = stringsFor(locale.languageCode);
      await page.show(tester, locale: locale);

      expect(find.text(strings.summarizationTitle), findsOneWidget);
      expect(find.text(strings.summarizationProviderOnDevice), findsOneWidget);
      expect(
        find.text(strings.summarizationProviderOnDeviceDescription),
        findsOneWidget,
      );
      expect(find.text('On this device'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sets up the local server in French', (tester) async {
    await page.show(tester, locale: const Locale('fr'));
    await tester.tap(find.byKey(const Key('provider-localServer')));
    await tester.pumpAndSettle();

    expect(find.text('Adresse du serveur'), findsOneWidget);
    expect(find.text('Clé d\'API (facultative)'), findsOneWidget);
    expect(find.text(stringsFor('fr').summarizationServerHelp), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('server-endpoint')),
      'http://192.168.1.5:11434',
    );
    await tester.pump();
    await page.testConnection(tester);

    expect(
      find.text('Connecté à http://192.168.1.5:11434 (2 modèles disponibles).'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('says no model is chosen in Hindi', (tester) async {
    await page.show(tester, locale: const Locale('hi'));
    await tester.tap(find.byKey(const Key('provider-onDevice')));
    await tester.pump();

    expect(find.text('कोई मॉडल नहीं चुना गया'), findsOneWidget);
    expect(find.text('मॉडल मैनेज करें'), findsOneWidget);
  });
}
