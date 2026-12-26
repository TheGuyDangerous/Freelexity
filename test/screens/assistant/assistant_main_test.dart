import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/main.dart' as app;
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/assistant_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/chosen_model.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(chosenModel));

  testWidgets('assistantMain boots the overlay from the platform route', (
    tester,
  ) async {
    tester.platformDispatcher.defaultRouteNameTestValue =
        '/assistant?source=assist&input=keyboard';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    app.assistantMain();
    await tester.pump();
    await tester.pump();

    final screen = tester.widget<AssistantScreen>(find.byType(AssistantScreen));
    expect(screen.autoListen, isFalse);
    expect(screen.controller.status, VoiceAssistantStatus.idle);
  });

  testWidgets('assistantMain reads the saved language', (tester) async {
    addTearDown(() => L10n.current = L10n.fallback);
    SharedPreferences.setMockInitialValues({
      ...chosenModel,
      LocaleProvider.prefsKey: 'hi',
    });
    tester.platformDispatcher.defaultRouteNameTestValue =
        '/assistant?source=assist&input=keyboard';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    app.assistantMain();
    await tester.pump();
    await tester.pump();

    final context = tester.element(find.byType(AssistantScreen));
    expect(Localizations.localeOf(context), const Locale('hi'));
  });
}
