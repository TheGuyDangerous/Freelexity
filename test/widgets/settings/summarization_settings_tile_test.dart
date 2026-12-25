import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/widgets/settings/summarization_settings_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpTile(WidgetTester tester, {VoidCallback? onChanged}) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: SummarizationSettingsTile(onChanged: onChanged)),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('shows Groq until another provider is chosen', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await pumpTile(tester);

    expect(find.text('Summarization provider'), findsOneWidget);
    expect(find.text('Using Groq (cloud)'), findsOneWidget);
  });

  testWidgets('shows the saved provider', (tester) async {
    SharedPreferences.setMockInitialValues(
        {LlmSettingsStore.providerKey: 'localServer'});

    await pumpTile(tester);

    expect(find.text('Using Local server'), findsOneWidget);
  });

  testWidgets('opens the summarization screen and reflects the change',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    var changed = 0;
    await pumpTile(tester, onChanged: () => changed++);

    await tester.tap(find.byKey(const Key('summarization-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Summarization'), findsOneWidget);

    await tester.tap(find.byKey(const Key('provider-onDevice')));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Using On this device'), findsOneWidget);
    expect(changed, 1);
  });
}
