import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/assistant_platform_bridge.dart';
import 'package:freelexity/utils/assistant_launch.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(AssistantPlatformBridge.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> calls;
  late AssistantPlatformBridge bridge;

  setUp(() {
    calls = [];
    bridge = AssistantPlatformBridge();
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    bridge.setRelaunchHandler(null);
  });

  void answerCalls() {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return null;
    });
  }

  test('finish, openAppSettings and openApp call the activity', () async {
    answerCalls();

    await bridge.finish();
    await bridge.openAppSettings();
    await bridge.openApp();

    expect(calls, ['finish', 'openAppSettings', 'openApp']);
  });

  test('finish pops the app when there is no assistant activity', () async {
    final platformCalls = <String>[];
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      platformCalls.add(call.method);
      return null;
    });

    await bridge.finish();

    expect(platformCalls, ['SystemNavigator.pop']);
  });

  test('the open calls are harmless without the activity', () async {
    await bridge.openApp();
    await bridge.openAppSettings();
  });

  test('hands a relaunch from the activity to the handler', () async {
    final launches = <AssistantLaunch>[];
    bridge.setRelaunchHandler(launches.add);

    await messenger.handlePlatformMessage(
      AssistantPlatformBridge.channelName,
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall(
          'relaunch',
          '/assistant?source=voice_command&input=keyboard',
        ),
      ),
      (_) {},
    );

    expect(launches, [
      const AssistantLaunch(
        trigger: AssistantTrigger.voiceCommand,
        autoListen: false,
      ),
    ]);
  });

  test('ignores other calls and stops after the handler is removed', () async {
    final launches = <AssistantLaunch>[];
    bridge.setRelaunchHandler(launches.add);
    Future<void> send(String method) => messenger.handlePlatformMessage(
      AssistantPlatformBridge.channelName,
      const StandardMethodCodec().encodeMethodCall(
        MethodCall(method, '/assistant'),
      ),
      (_) {},
    );

    await send('somethingElse');
    bridge.setRelaunchHandler(null);
    await send('relaunch');

    expect(launches, isEmpty);
  });

  test('AssistantActivity reports how fast the overlay appears', () {
    final kotlin = File(
      'android/app/src/main/kotlin/com/sannidhya/freelexity/AssistantActivity.kt',
    ).readAsStringSync();

    expect(kotlin, contains('override fun onFlutterUiDisplayed()'));
    expect(kotlin, contains('SystemClock.elapsedRealtime() - startedAt'));
    expect(kotlin, contains('reportFullyDrawn()'));
    expect(kotlin, contains('"${AssistantPlatformBridge.channelName}"'));
  });
}
