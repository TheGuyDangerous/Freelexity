import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/assistant_platform_bridge.dart';

void main() {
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
