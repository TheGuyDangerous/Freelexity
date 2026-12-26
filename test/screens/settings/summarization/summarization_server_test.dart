import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/settings/summarization_settings_page.dart';

void main() {
  late SummarizationSettingsPage page;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    page = SummarizationSettingsPage();
  });

  tearDown(() => page.dispose());

  testWidgets('sets up and tests a local server', (tester) async {
    await page.show(tester);

    await tester.tap(find.byKey(const Key('provider-localServer')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('server-endpoint')),
      'http://192.168.1.5:11434',
    );
    await tester.pump();
    await page.testConnection(tester);

    expect(
      find.text('Connected to http://192.168.1.5:11434 (2 models available).'),
      findsOneWidget,
    );
    final modelField = tester.widget<TextField>(
      find.byKey(const Key('server-model')),
    );
    expect(modelField.controller!.text, 'llama3.2:1b');

    await tester.tap(find.byKey(const Key('server-model-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('qwen2.5:0.5b').last);
    await tester.pumpAndSettle();

    final saved = await LlmSettingsStore().load();
    expect(saved.provider, SummarizationProviderType.localServer);
    expect(saved.serverEndpoint, 'http://192.168.1.5:11434');
    expect(saved.serverModel, 'qwen2.5:0.5b');
  });

  testWidgets('shows a failed connection test', (tester) async {
    await page.show(tester);
    await tester.tap(find.byKey(const Key('provider-localServer')));
    await tester.pumpAndSettle();

    await page.testConnection(tester);

    expect(
      find.textContaining('Enter the local server address'),
      findsOneWidget,
    );
  });
}
