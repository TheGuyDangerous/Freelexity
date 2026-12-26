import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/screens/assistant/assistant_app.dart';
import 'package:freelexity/services/voice_assistant/assistant_platform_bridge.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/services/voice_assistant/assistant_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'assistant_controller_setup.dart';

const channel = MethodChannel(AssistantPlatformBridge.channelName);
const assist = AssistantLaunch(trigger: AssistantTrigger.assist);
late List<String> platformCalls;
late List<String> openedUrls;

void setUpAssistantApp() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    platformCalls = [];
    openedUrls = [];
  });
  setUpAssistantController();
}

Future<void> showApp(
  WidgetTester tester,
  AssistantLaunch launch, {
  Locale? locale,
  AssistantSettings settings = const AssistantSettings(),
  bool appOpens = true,
}) async {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (call) async {
        platformCalls.add(call.method);
        if (!appOpens && call.method == 'openApp') {
          throw MissingPluginException();
        }
        return null;
      });
  addTearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider(locale)),
      ],
      child: AssistantApp(
        launch: launch,
        settings: settings,
        controller: controller,
        bridge: AssistantPlatformBridge(),
        openUrl: (url) async => openedUrls.add(url),
        threadBuilder: (answer) =>
            Scaffold(body: Text('Thread: ${answer.query}')),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> getAnswer(WidgetTester tester) async {
  input.finalWords = 'capital of France';
  unawaited(controller.finishListening());
  await tester.pump();
  await tester.pump();
}
