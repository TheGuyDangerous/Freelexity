import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/summarization/summarization_settings_screen.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/settings/slow_summarization_controller.dart';
import '../../../helpers/settings/summarization_settings_page.dart';

void main() {
  late SummarizationSettingsPage page;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    page = SummarizationSettingsPage();
  });

  tearDown(() => page.dispose());

  testWidgets('offers the three providers with the phone chosen by default', (
    tester,
  ) async {
    await page.show(tester);

    expect(find.text('Claude (cloud)'), findsOneWidget);
    expect(find.text('Local server'), findsOneWidget);
    expect(find.text('On this device'), findsOneWidget);
    final phone = tester.widget<ListTile>(
      find.byKey(const Key('provider-onDevice')),
    );
    expect(phone.selected, isTrue);
    expect(find.byKey(const Key('server-endpoint')), findsNothing);
    expect(find.byKey(const Key('manage-models')), findsOneWidget);
  });

  testWidgets('closing the screen before the settings load is safe', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.serverEndpointKey: 'http://192.168.1.5:11434',
    });
    final gate = Completer<void>();
    final slow = SlowController(gate, modelStore: page.modelStore);
    addTearDown(slow.dispose);
    await tester.pumpWidget(
      MaterialApp(home: SummarizationSettingsScreen(controller: slow)),
    );

    await tester.pumpWidget(const SizedBox());
    gate.complete();
    await tester.pump();

    expect(slow.isLoaded, isTrue);
    expect(tester.takeException(), isNull);
  });
}
