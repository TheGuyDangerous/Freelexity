import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/assistant_screen.dart';
import 'package:freelexity/services/voice_assistant/assistant_handoff.dart';
import 'package:freelexity/services/voice_assistant/assistant_platform_bridge.dart';

import '../../helpers/assistant/assistant_app_page.dart';
import '../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantApp();

  Future<void> relaunch(WidgetTester tester, String route) async {
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          AssistantPlatformBridge.channelName,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall('relaunch', route),
          ),
          (_) {},
        );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('"Open in app" hands the answer to the app', (tester) async {
    await showApp(tester, assist);
    await getAnswer(tester);

    await tester.tap(find.text('Open in app'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(platformCalls, contains('openApp'));
    expect(output.stopCalls, 1, reason: 'the voice stops');
    expect(
      find.text('Thread: capital of France'),
      findsNothing,
      reason: 'the thread opens in the app, not in the overlay',
    );
    final handed = await const AssistantHandoff().take();
    expect(handed!.query, 'capital of France');
    expect(handed.summary, '**Paris** is the capital of France.');
    expect(handed.sources.single.url, 'https://en.wikipedia.org/wiki/Paris');
  });

  testWidgets('"Open in app" shows the thread in the overlay without an app', (
    tester,
  ) async {
    await showApp(tester, assist, appOpens: false);
    await getAnswer(tester);

    await tester.tap(find.text('Open in app'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Thread: capital of France'), findsOneWidget);
    expect(
      await const AssistantHandoff().take(),
      isNull,
      reason: 'nothing is left waiting for the app',
    );
  });

  testWidgets('another assist gesture goes back to the circle and listens', (
    tester,
  ) async {
    await showApp(tester, assist, appOpens: false);
    await getAnswer(tester);
    await tester.tap(find.text('Open in app'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await relaunch(tester, '/assistant?source=assist');
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Thread: capital of France'), findsNothing);
    expect(find.byType(AssistantScreen), findsOneWidget);
    expect(controller.status, VoiceAssistantStatus.listening);
    expect(input.startCalls, 2);
  });
}
