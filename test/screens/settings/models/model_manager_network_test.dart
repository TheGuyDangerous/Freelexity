import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/model_manager_page.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  final qwen = catalogModel('qwen2.5-0.5b');
  final download = find.byKey(Key('download-${qwen.id}'));
  late ModelManagerSetup setup;
  late ModelManagerController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    controller = setup.createController();
  });

  tearDown(() {
    controller.dispose();
    setup.deleteFiles();
  });

  for (final (answer, call) in [
    ('wait-for-wifi', 'enqueue ${qwen.id} on Wi-Fi'),
    ('use-mobile-data', 'enqueue ${qwen.id}'),
  ]) {
    testWidgets('asks before mobile data: $answer', (tester) async {
      setup.fakes.network.change(mobile: true);
      await showModelManager(tester, controller);
      await tapAndSettle(tester, download);
      expect(find.text('Use mobile data?'), findsOneWidget);
      expect(setup.fakes.downloader.calls, isEmpty);

      await tapAndSettle(tester, find.byKey(Key(answer)));

      expect(setup.fakes.downloader.calls, [call]);
    });
  }

  for (final locale in translatedLocales) {
    testWidgets('the question fits in ${locale.languageCode}', (tester) async {
      setup.fakes.network.change(mobile: true);
      await showModelManager(tester, controller, locale: locale);
      await tapAndSettle(tester, download);
      usePhoneSize(tester);
      await tester.pump();

      final strings = stringsFor(locale.languageCode);
      expect(find.text(strings.modelsMobileTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('says what a download waits for', (tester) async {
    await showModelManager(tester, controller);
    await tapAndSettle(tester, download);

    setup.fakes.network.change(offline: true);
    await tester.pump();
    expect(find.text('Waiting for a connection'), findsOneWidget);

    setup.fakes.network.change(mobile: true);
    await tester.pump();
    expect(find.text('Waiting for Wi-Fi'), findsOneWidget);

    setup.fakes.network.change();
    await tester.pump();
    expect(find.textContaining('of 491 MB'), findsOneWidget);
  });
}
