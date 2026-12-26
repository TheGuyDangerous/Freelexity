import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/search/voice_input_controller.dart';
import 'package:freelexity/widgets/search/voice_problem_message.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../helpers/l10n.dart';

class FakeUrlLauncher extends Fake
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {
  final launched = <String>[];

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    return true;
  }
}

void main() {
  Future<int> pumpMessage(
    WidgetTester tester,
    VoiceInputProblem problem, {
    Locale locale = const Locale('en'),
  }) async {
    var dismissed = 0;
    await tester.pumpWidget(
      localizedApp(
        locale: locale,
        home: Scaffold(
          body: VoiceProblemMessage(
            problem: problem,
            onDismissed: () => dismissed++,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(IconButton));
    return dismissed;
  }

  testWidgets('says what went wrong and can be dismissed', (tester) async {
    final dismissed = await pumpMessage(tester, VoiceInputProblem.nothingHeard);

    expect(
      find.text('Did not hear anything. Tap the microphone to try again.'),
      findsOneWidget,
    );
    expect(find.byTooltip('Dismiss'), findsOneWidget);
    expect(dismissed, 1);
  });

  for (final locale in translatedLocales) {
    testWidgets('explains every problem in ${locale.languageCode}', (
      tester,
    ) async {
      final strings = stringsFor(locale.languageCode);
      for (final problem in VoiceInputProblem.values) {
        await pumpMessage(tester, problem, locale: locale);

        final text = VoiceProblemMessage.textFor(problem, strings);
        expect(find.text(text), findsOneWidget, reason: '$problem');
        expect(
          text,
          isNot(VoiceProblemMessage.textFor(problem, stringsFor('en'))),
          reason: '$problem is still in English',
        );
      }
      expect(find.byTooltip(strings.messageDismiss), findsOneWidget);
    });
  }

  test('names the app in the permission message', () {
    expect(
      VoiceProblemMessage.textFor(
        VoiceInputProblem.permissionDenied,
        stringsFor('hi'),
      ),
      startsWith('Freelexity के लिए माइक्रोफ़ोन बंद है।'),
    );
  });

  final settings = find.text('Open Settings');

  testWidgets('a blocked microphone can be allowed from here on iOS', (
    tester,
  ) async {
    final real = UrlLauncherPlatform.instance;
    final launcher = FakeUrlLauncher();
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = real);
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
