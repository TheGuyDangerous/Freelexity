import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/thread/fake_url_launcher.dart';
import '../../helpers/voice_input/voice_problem_page.dart';

import 'package:freelexity/screens/search/voice/voice_input_status.dart';

void main() {
  final settings = find.text('Open Settings');

  testWidgets('a blocked microphone can be allowed from here on iOS', (
    tester,
  ) async {
    final launcher = useFakeUrlLauncher();
    await pumpMessage(tester, VoiceInputProblem.permissionDenied);

    await tester.tap(settings);

    expect(launcher.launched, ['app-settings:']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('other problems have nothing to do with the settings', (
    tester,
  ) async {
    await pumpMessage(tester, VoiceInputProblem.nothingHeard);

    expect(settings, findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Android has no link to its settings', (tester) async {
    await pumpMessage(tester, VoiceInputProblem.permissionDenied);

    expect(settings, findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('the settings button is in the app language and fits', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(375, 667);
    addTearDown(tester.view.reset);
    for (final (language, label) in [
      ('es', 'Abrir Ajustes'),
      ('fr', 'Ouvrir les réglages'),
      ('hi', 'सेटिंग्स खोलें'),
    ]) {
      await pumpMessage(
        tester,
        VoiceInputProblem.permissionDenied,
        locale: Locale(language),
      );
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
