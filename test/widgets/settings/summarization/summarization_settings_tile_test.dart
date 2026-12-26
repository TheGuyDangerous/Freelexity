import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/widgets/settings/summarization/summarization_settings_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';

void main() {
  Future<void> pumpTile(WidgetTester tester, {VoidCallback? onChanged}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SummarizationSettingsTile(onChanged: onChanged)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the phone until another provider is chosen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await pumpTile(tester);

    expect(find.text('Summarization provider'), findsOneWidget);
    expect(find.text('Using On this device'), findsOneWidget);
  });

  testWidgets('shows the saved provider', (tester) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });

    await pumpTile(tester);

    expect(find.text('Using Local server'), findsOneWidget);
  });

  testWidgets('opens the summarization screen and reflects the change', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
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

  testWidgets('names the provider in the app language', (tester) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });

    await tester.pumpWidget(
      localizedApp(
        locale: const Locale('es'),
        home: const Scaffold(body: SummarizationSettingsTile()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Proveedor de resúmenes'), findsOneWidget);
    expect(find.text('Usando: En este dispositivo'), findsOneWidget);
  });
}
