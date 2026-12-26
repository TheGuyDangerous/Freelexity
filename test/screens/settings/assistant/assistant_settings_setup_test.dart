import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/assistant/assistant_settings_page.dart';

void main() {
  late AssistantSettingsPage page;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    page = AssistantSettingsPage();
  });

  testWidgets('explains the assistant and how to make it the default', (
    tester,
  ) async {
    await page.show(tester);

    expect(find.text('Voice assistant'), findsOneWidget);
    expect(
      find.textContaining('can be your phone\'s digital assistant'),
      findsOneWidget,
    );
    expect(
      find.text('Freelexity is not your digital assistant yet.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Set as digital assistant'));
    await tester.pump();

    expect(page.setup.opened, 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('says when Freelexity already is the assistant', (tester) async {
    page.setup.isDefault = true;
    await page.show(tester);

    expect(find.text('Freelexity is your digital assistant.'), findsOneWidget);
    expect(find.text('Open Android settings'), findsOneWidget);
  });

  testWidgets('checks again after coming back from Android settings', (
    tester,
  ) async {
    await page.show(tester);
    page.setup.isDefault = true;

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Freelexity is your digital assistant.'), findsOneWidget);
  });

  testWidgets('points to the settings app when Android cannot open them', (
    tester,
  ) async {
    page.setup.opens = false;
    await page.show(tester);

    await tester.tap(find.byKey(const Key('assistant-open-system-settings')));
    await tester.pump();

    expect(
      find.textContaining('Default apps > Digital assistant app'),
      findsOneWidget,
    );
  });
}
