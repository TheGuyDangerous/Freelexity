import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/assistant_platform_bridge.dart';
import 'package:freelexity/utils/assistant_launch.dart';

void main() {
  group('AssistantLaunch.fromRoute', () {
    // These are the routes AssistantActivity.routeFor builds.
    test('reads the assist gesture', () {
      expect(
        AssistantLaunch.fromRoute('/assistant?source=assist'),
        const AssistantLaunch(
          trigger: AssistantTrigger.assist,
          autoListen: true,
        ),
      );
    });

    test('reads a headset voice command', () {
      expect(
        AssistantLaunch.fromRoute('/assistant?source=voice_command').trigger,
        AssistantTrigger.voiceCommand,
      );
    });

    test('waits for a tap when the user prefers the keyboard', () {
      final launch = AssistantLaunch.fromRoute(
        '/assistant?source=assist&input=keyboard',
      );

      expect(launch.trigger, AssistantTrigger.assist);
      expect(launch.autoListen, isFalse);
    });

    test('falls back to a plain voice launch for anything else', () {
      for (final route in [
        null,
        '',
        '/',
        '/home',
        '/assistant?source=nonsense',
        '/assistant',
        'http://[broken',
      ]) {
        final launch = AssistantLaunch.fromRoute(route);
        expect(launch.trigger, AssistantTrigger.unknown, reason: '$route');
        expect(launch.autoListen, isTrue, reason: '$route');
      }
    });

    test('round-trips through toRoute', () {
      for (final launch in [
        const AssistantLaunch(trigger: AssistantTrigger.assist),
        const AssistantLaunch(
          trigger: AssistantTrigger.voiceCommand,
          autoListen: false,
        ),
        const AssistantLaunch(),
      ]) {
        expect(AssistantLaunch.fromRoute(launch.toRoute()), launch);
      }
    });
  });

  test('isAssistantRoute only matches the assistant path', () {
    expect(AssistantLaunch.isAssistantRoute('/assistant'), isTrue);
    expect(
      AssistantLaunch.isAssistantRoute('/assistant?source=assist'),
      isTrue,
    );
    expect(AssistantLaunch.isAssistantRoute('/'), isFalse);
    expect(AssistantLaunch.isAssistantRoute('/assistants'), isFalse);
    expect(AssistantLaunch.isAssistantRoute(null), isFalse);
  });

  // The Android half of the launch cannot run in a Dart test, so check that
  // it still says what the Dart half expects.
  group('Android side', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final activity = File(
      'android/app/src/main/kotlin/com/sannidhya/freelexity/AssistantActivity.kt',
    ).readAsStringSync();

    String activityBlock() {
      final start = manifest.indexOf('android:name=".AssistantActivity"');
      expect(start, isNot(-1), reason: 'AssistantActivity is declared');
      return manifest.substring(start, manifest.indexOf('</activity>', start));
    }

    test('the activity handles ASSIST and VOICE_COMMAND as a default', () {
      final block = activityBlock();
      final filters = RegExp(r'<intent-filter>([\s\S]*?)</intent-filter>')
          .allMatches(block)
          .map((m) => m.group(1)!)
          .toList();

      for (final action in [
        'android.intent.action.ASSIST',
        'android.intent.action.VOICE_COMMAND',
      ]) {
        final filter = filters.firstWhere(
          (f) => f.contains(action),
          orElse: () => fail('no intent filter for $action'),
        );
        expect(filter, contains('android.intent.category.DEFAULT'));
      }
      expect(block, contains('android:exported="true"'));
      expect(block, contains('android:theme="@style/AssistantTheme"'));
    });

    test('the overlay theme is translucent', () {
      final styles = File(
        'android/app/src/main/res/values/assistant_styles.xml',
      ).readAsStringSync();

      expect(styles, contains('name="AssistantTheme"'));
      expect(styles, contains('Theme.Translucent'));
      expect(styles, contains('<item name="android:windowIsTranslucent">true'));
    });

    test('the activity builds the routes and channel Dart reads', () {
      expect(activity, contains('"/assistant?source=\$source"'));
      expect(activity, contains('Intent.ACTION_ASSIST -> "assist"'));
      expect(
        activity,
        contains('Intent.ACTION_VOICE_COMMAND -> "voice_command"'),
      );
      expect(activity, contains('"&input=keyboard"'));
      expect(
        activity,
        contains('CHANNEL = "${AssistantPlatformBridge.channelName}"'),
      );
      expect(activity, contains('"assistantMain"'));
      expect(activity, contains('BackgroundMode.transparent'));
      for (final method in [
        'finish',
        'openAppSettings',
        'openApp',
        'relaunch',
      ]) {
        expect(activity, contains('"$method"'));
      }
    });

    test('main.dart exposes the entry point the activity runs', () {
      final main = File('lib/main.dart').readAsStringSync();

      expect(main, contains("@pragma('vm:entry-point')\nvoid assistantMain()"));
    });
  });
}
