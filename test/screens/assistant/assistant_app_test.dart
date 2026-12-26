import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/assistant_screen.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings.dart';
import 'package:freelexity/services/voice_assistant/assistant_launch.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/assistant/assistant_app_page.dart';
import '../../helpers/assistant/assistant_controller_setup.dart';

import 'package:freelexity/services/voice_assistant/settings/assistant_settings_store.dart';

void main() {
  setUpAssistantApp();

  testWidgets('the assist gesture opens the overlay listening', (tester) async {
    await showApp(tester, assist);

    expect(find.byType(AssistantScreen), findsOneWidget);
    expect(controller.status, VoiceAssistantStatus.listening);
  });

  testWidgets('a keyboard preference waits for a tap', (tester) async {
    await showApp(
      tester,
      const AssistantLaunch(
        trigger: AssistantTrigger.assist,
        autoListen: false,
      ),
    );

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(input.startCalls, 0);
  });

  testWidgets('waits for a tap when Settings say so', (tester) async {
    await showApp(
      tester,
      assist,
      settings: const AssistantSettings(listenOnOpen: false),
    );

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(input.startCalls, 0);

    await tester.tap(find.byType(VoiceCircle));
    await tester.pump();
    expect(controller.status, VoiceAssistantStatus.listening);
  });

  testWidgets('remembers where the circle was dragged', (tester) async {
    await showApp(tester, assist);

    await tester.drag(
      find.byKey(const ValueKey('assistant-drag')),
      const Offset(0, -150),
    );
    await tester.pump();

    final position = await const AssistantSettingsStore().load();
    expect(position.position, lessThan(AssistantSettings.bottom));
  });

  testWidgets('closing the overlay finishes the activity', (tester) async {
    await showApp(tester, assist);

    await tester.tap(find.byKey(const ValueKey('assistant-close')));
    await tester.pump();

    expect(platformCalls, ['finish']);
    expect(input.cancelCalls, 1);
  });

  testWidgets('closing the app releases the controller', (tester) async {
    await showApp(tester, assist);

    await tester.pumpWidget(const SizedBox());

    expect(input.cancelCalls, 1);
    expect(
      () => controller.addListener(() {}),
      throwsFlutterError,
      reason: 'disposed',
    );
  });

  testWidgets('the overlay is shown in the language picked in the app', (
    tester,
  ) async {
    addTearDown(() => L10n.current = L10n.fallback);
    await showApp(tester, assist, locale: const Locale('es'));

    final context = tester.element(find.byType(AssistantScreen));
    expect(Localizations.localeOf(context), const Locale('es'));
    expect(L10n.current.localeName, 'es');
  });
}
