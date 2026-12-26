import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/assistant_platform_bridge.dart';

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
}
