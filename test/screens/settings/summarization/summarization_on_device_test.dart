import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/summarization/summarization_settings_controller.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/settings/summarization_settings_page.dart';

void main() {
  late SummarizationSettingsPage page;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    page = SummarizationSettingsPage();
  });

  tearDown(() => page.dispose());

  testWidgets('on-device mode shows the model and opens the manager', (
    tester,
  ) async {
    File('${page.dir.path}/mine.gguf').writeAsBytesSync(fakeGgufBytes);
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
      LlmSettingsStore.onDeviceModelKey: 'mine.gguf',
    });
    await page.show(tester);

    expect(find.text('mine.gguf'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('manage-models')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('manage-models')));
    await tester.pumpAndSettle();
    expect(find.text('manager page'), findsOneWidget);
  });

  testWidgets('on-device mode without a model says so', (tester) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });
    await page.show(tester);

    expect(find.text('No model selected'), findsOneWidget);
  });

  testWidgets('a 32-bit phone is told it cannot run on-device models', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });
    page.controller.dispose();
    page.controller = SummarizationSettingsController(
      modelStore: page.modelStore,
      onDeviceSupported: false,
    );
    await page.show(tester, locale: const Locale('es'));

    expect(find.byKey(const Key('on-device-unsupported')), findsOneWidget);
    expect(find.text(stringsFor('es').onDeviceUnsupportedCpu), findsOneWidget);
    expect(find.byKey(const Key('manage-models')), findsNothing);
  });
}
