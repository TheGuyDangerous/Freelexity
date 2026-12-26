import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/assistant/assistant_settings_page.dart';

import 'package:freelexity/services/voice_assistant/settings/assistant_choices.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings_store.dart';

void main() {
  late AssistantSettingsPage page;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    page = AssistantSettingsPage();
  });

  testWidgets('saves every choice straight away', (tester) async {
    await page.show(tester);

    await tester.tap(find.text('Listen right away'));
    await tester.tap(find.text('Haptic feedback'));
    await tester.tap(find.text('Large'));
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();

    final settings = await savedAssistantSettings();
    expect(settings.listenOnOpen, isFalse);
    expect(settings.hapticFeedback, isFalse);
    expect(settings.circleSize, AssistantCircleSize.large);
    expect(settings.animation, AssistantAnimation.off);
  });

  testWidgets('puts a moved circle back at the bottom', (tester) async {
    await const AssistantSettingsStore().savePosition(-0.5);
    await page.show(tester);

    await tester.tap(find.byKey(const Key('assistant-position-reset')));
    await tester.pumpAndSettle();

    expect((await savedAssistantSettings()).position, AssistantSettings.bottom);
    expect(find.byKey(const Key('assistant-position-reset')), findsNothing);
  });

  testWidgets(
    'keeps where the overlay left the circle while the page is open',
    (tester) async {
      await page.show(tester);
      await const AssistantSettingsStore().savePosition(-0.5);

      await tester.tap(find.byKey(const Key('assistant-haptics')));
      await tester.pumpAndSettle();

      final settings = await savedAssistantSettings();
      expect(settings.hapticFeedback, isFalse);
      expect(settings.position, -0.5);
    },
  );

  testWidgets('shows what was saved before', (tester) async {
    await const AssistantSettingsStore().save(
      const AssistantSettings(
        listenOnOpen: false,
        circleSize: AssistantCircleSize.small,
      ),
    );
    await page.show(tester);

    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(const Key('assistant-listen-on-open')),
          )
          .value,
      isFalse,
    );
    expect(
      tester
          .widget<SegmentedButton<AssistantCircleSize>>(
            find.byKey(const Key('assistant-circle-size')),
          )
          .selected,
      {AssistantCircleSize.small},
    );
  });
}
