import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/assistant_launch.dart';

void main() {
  group('AssistantLaunch.fromRoute', () {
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
}
