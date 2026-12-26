import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/services/llm/on_device/catalog/model_catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/model_manager_page.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  late ModelManagerSetup setup;
  late ModelManagerController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    controller = setup.createController(
      totalRam: 4000000000,
      freeRam: 1500000000,
    );
  });

  tearDown(() {
    controller.dispose();
    setup.deleteFiles();
  });

  for (final locale in translatedLocales) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final strings = stringsFor(locale.languageCode);
      await showModelManager(tester, controller, locale: locale);
      tester.view.physicalSize = const Size(1080, 24000);
      tester.view.devicePixelRatio = 3;
      await tester.pump();

      expect(find.text(strings.modelsTitle), findsOneWidget);
      expect(find.text(strings.modelsDownloadHeading), findsOneWidget);
      expect(find.text(strings.modelsRecommended), findsOneWidget);
      expect(find.text(strings.modelDescriptionPhi), findsOneWidget);
      expect(find.text(strings.modelsNoneLoaded), findsOneWidget);
      expect(find.text('Download a model'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('translates the description of every curated model', (
    tester,
  ) async {
    await showModelManager(tester, controller, locale: const Locale('es'));

    for (final model in curatedModels) {
      final card = find.byKey(Key('curated-${model.id}'));
      expect(
        find.descendant(of: card, matching: find.text(model.description)),
        findsNothing,
        reason: '${model.id} has no translated description',
      );
    }
  });

  testWidgets('writes sizes and RAM the French way', (tester) async {
    await showModelManager(tester, controller, locale: const Locale('fr'));

    expect(
      tester.widget<Text>(find.byKey(const Key('storage-used'))).data,
      '0\u00A0o',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('device-ram'))).data,
      '1,50\u00A0Go libres sur 4,00\u00A0Go',
    );
    expect(find.text('Télécharger 808\u00A0Mo'), findsOneWidget);
    final phi = find.byKey(Key('curated-${catalogModel('phi-3.5').id}'));
    expect(
      find.descendant(
        of: phi,
        matching: find.text(
          'Sans doute trop lourd pour ce téléphone (4,00\u00A0Go de RAM).',
        ),
      ),
      findsOneWidget,
    );
  });
}
