import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(AssistantSetup.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> calls;

  void answer(Object? Function(MethodCall call) handler) {
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return handler(call);
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  test('asks Android whether Freelexity is the assistant', () async {
    answer((_) => true);

    expect(await AssistantSetup().isDefaultAssistant(), isTrue);
    expect(calls, ['isDefaultAssistant']);
  });

  test('opens the assistant settings and says whether it could', () async {
    answer((call) => call.method == 'openAssistantSettings');

    expect(await AssistantSetup().openSystemSettings(), isTrue);
    expect(calls, ['openAssistantSettings']);
  });

  test('knows nothing outside Android', () async {
    messenger.setMockMethodCallHandler(channel, null);

    expect(await AssistantSetup().isDefaultAssistant(), isNull);
    expect(await AssistantSetup().openSystemSettings(), isFalse);
  });

  test('survives a failing platform side', () async {
    answer((_) => throw PlatformException(code: 'error'));

    expect(await AssistantSetup().isDefaultAssistant(), isNull);
    expect(await AssistantSetup().openSystemSettings(), isFalse);
  });

  test('MainActivity answers on the same channel', () {
    final kotlin = File(
      'android/app/src/main/kotlin/com/sannidhya/freelexity/MainActivity.kt',
    ).readAsStringSync();

    expect(kotlin, contains('"${AssistantSetup.channelName}"'));
    expect(kotlin, contains('"isDefaultAssistant"'));
    expect(kotlin, contains('"openAssistantSettings"'));
    expect(kotlin, contains('RoleManager.ROLE_ASSISTANT'));
    expect(kotlin, contains('Settings.ACTION_VOICE_INPUT_SETTINGS'));
  });
}
