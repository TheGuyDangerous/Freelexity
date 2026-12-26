import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/assistant_platform_bridge.dart';
import 'package:freelexity/services/voice_assistant/assistant_launch.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late AssistantPlatformBridge bridge;

  setUp(() => bridge = AssistantPlatformBridge());
  tearDown(() => bridge.setRelaunchHandler(null));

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
}
